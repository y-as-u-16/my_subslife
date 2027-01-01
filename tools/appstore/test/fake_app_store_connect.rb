require 'json'
require 'openssl'
require 'spaceship'

# App Store Connect の代わりに応答し、受け取った通信を記録する。fastlane の処理は本物を通す。
class FakeAppStoreConnect < Faraday::Adapter
  APP_ID = '1'.freeze
  DRAFT_ID = 'draft'.freeze

  class << self
    attr_accessor :requests, :versions, :locales, :app_info_state, :draft_items, :app_found, :failure,
                  :list_failure, :creation_failure, :read_back_failure, :created_attributes, :creations,
                  :builds, :selected_build, :release_type, :age_rating, :submissions, :allowed_writes, :writes,
                  :write_responses, :ignored_writes, :on_write, :listing

    def reset
      self.requests = []
      self.versions = []
      self.locales = %w[ja en-US]
      self.app_info_state = 'PREPARE_FOR_SUBMISSION'
      self.draft_items = []
      self.app_found = true
      self.failure = nil
      self.list_failure = nil
      self.creation_failure = nil
      self.read_back_failure = nil
      # nil のあいだは、作成の通信も「読み取り以外」として止める。
      self.created_attributes = nil
      self.creations = []
      self.listing = nil
      reset_review
    end

    def reset_review
      self.builds = []
      self.selected_build = nil
      self.release_type = 'AFTER_APPROVAL'
      self.age_rating = {}
      self.submissions = []
      # ここに入れた操作だけを受け付ける。:select_build・:create_draft・:add_item・:submit
      self.allowed_writes = []
      self.writes = []
      self.write_responses = {}
      self.ignored_writes = []
      self.on_write = nil
    end

    def respond(method, url, request_body)
      requests << [method, url.path]
      answer = listing&.respond(method, url, request_body)
      return answer if answer
      return create_version(JSON.parse(request_body)) if created_attributes && [method, url.path] == [:post, '/v1/appStoreVersions']

      operation = operation_for(method, url.path)
      return write(operation, JSON.parse(request_body).fetch('data')) if allowed_writes.include?(operation)
      raise "読み取り以外の通信です: #{method} #{url.path}" unless method == :get
      return failure if failure
      return list_failure if list_failure && url.path.end_with?('/appStoreVersions')
      return read_back_failure if read_back_failure && url.path.match?(%r{/appStoreVersions/})

      [200, body(url.path, URI.decode_www_form(url.query.to_s).to_h)]
    end

    def operation_for(method, path)
      case [method, path]
      in [:patch, %r{\A/v1/appStoreVersions/[^/]+\z}] then :select_build
      in [:post, '/v1/reviewSubmissions'] then :create_draft
      in [:post, '/v1/reviewSubmissionItems'] then :add_item
      in [:patch, %r{\A/v1/reviewSubmissions/[^/]+\z}] then :submit
      else nil
      end
    end

    def write(operation, data)
      writes << [operation, data]
      apply(operation, data) unless ignored_writes.include?(operation)
      on_write&.call(operation)
      write_responses[operation] || [200, { data: resource(data.fetch('type'), data.fetch('id', DRAFT_ID), {}) }]
    end

    def apply(operation, data)
      case operation
      when :select_build then self.selected_build = data.dig('relationships', 'build', 'data', 'id')
      when :add_item
        change_state(data.dig('relationships', 'appStoreVersion', 'data', 'id'), 'READY_FOR_REVIEW')
        self.draft_items = %w[item]
      when :submit then change_state(versions.find { |_, state| state == 'READY_FOR_REVIEW' }&.first, 'WAITING_FOR_REVIEW')
      end
    end

    def change_state(number, state)
      self.versions = versions.map { |item| item.first == number ? [number, state] : item }
    end

    def body(path, query)
      case path
      when %r{/apps\z} then { data: app_found ? [resource('apps', APP_ID, bundleId: AppStore::APP_IDENTIFIER)] : [] }
      when %r{/appStoreVersions\z} then version_list(query['filter[appVersionState]'], includes: query['include'])
      when %r{/appStoreVersions/new\z} then { data: created_version }
      when %r{/appStoreVersionLocalizations\z}
        { data: locales.map { |locale| resource('appStoreVersionLocalizations', locale, locale: locale) } }
      when %r{/appStoreVersions/([^/]+)\z} then version_list(nil, $1, includes: query['include']).then { |list| list.merge(data: list[:data].first) }
      when %r{/ageRatingDeclaration\z} then { data: resource('ageRatingDeclarations', '1', age_rating) }
      when %r{/appInfos\z} then { data: [resource('appInfos', '1', state: app_info_state)] }
      when %r{/reviewSubmissions\z} then submission_body(query['filter[state]'])
      when %r{/builds\z} then build_list(query['filter[preReleaseVersion.version]'])
      else raise "用意していない通信です: #{path}"
      end
    end

    def create_version(request)
      creations << request.fetch('data')
      creation_failure || [201, { data: created_version }]
    end

    def created_version
      sent = creations.last.fetch('attributes')
      resource('appStoreVersions', 'new', { 'appVersionState' => 'PREPARE_FOR_SUBMISSION' }.merge(sent, created_attributes))
    end

    # 本物は、include で頼まれた関連だけを返す。
    def version_list(states, number = nil, includes:)
      found = versions.select { |id, state| (states.nil? || states.split(',').include?(state)) && (number.nil? || id == number) }
      data = found.map { |id, state| version_resource(id, state) }
      return { data: data.map { |item| item.except(:relationships) } } unless includes.to_s.split(',').include?('build')

      { data: data, included: builds.map { |build| build_resource(build) } }
    end

    # 公開済みの版のビルドと取り違えないよう、選んだビルドは公開前の版にだけ付ける。
    def version_resource(number, state)
      finished = %w[READY_FOR_DISTRIBUTION REPLACED_WITH_NEW_VERSION].include?(state)
      linked = selected_build && !finished ? { type: 'builds', id: selected_build } : nil
      resource('appStoreVersions', number, versionString: number, appVersionState: state, releaseType: release_type,
                                           earliestReleaseDate: '2027-02-01T00:00:00Z')
        .merge(relationships: { build: { data: linked } })
    end

    def build_list(version)
      found = builds.select { |build| build.fetch(:app_version) == version }
      releases = found.map do |build|
        resource('preReleaseVersions', build.fetch(:app_version), version: build.fetch(:app_version), platform: 'IOS')
      end
      { data: found.map { |build| build_resource(build) }, included: releases.uniq }
    end

    def build_resource(build)
      resource('builds', build.fetch(:id), version: build.fetch(:number), processingState: build.fetch(:state, 'VALID'),
                                           expired: build.fetch(:expired, false),
                                           usesNonExemptEncryption: build.fetch(:encryption, false))
        .merge(relationships: { preReleaseVersion: { data: { type: 'preReleaseVersions', id: build.fetch(:app_version) } } })
    end

    def submission_body(states)
      return draft_body if states == 'READY_FOR_REVIEW'

      { data: submissions.map { |state| resource('reviewSubmissions', state, state: state) } }
    end

    def draft_body
      return { data: [] } if draft_items.empty?

      items = draft_items.map { |id| { type: 'reviewSubmissionItems', id: id } }
      submission = resource('reviewSubmissions', '1', state: 'READY_FOR_REVIEW')
      { data: [submission.merge(relationships: { items: { data: items } })],
        included: draft_items.map { |id| resource('reviewSubmissionItems', id, {}) } }
    end

    def resource(type, id, attributes)
      { type: type, id: id, attributes: attributes }
    end
  end

  def call(env)
    super
    status, body = self.class.respond(env.method, env.url, env.body)
    save_response(env, status, JSON.generate(body), { 'Content-Type' => 'application/json' })
    @app.call(env)
  end

  Faraday::Adapter.register_middleware(fake_app_store_connect: self)
  # fastlane は、断られた通信を 3 秒ずつ待って送り直す。
  Spaceship::Client.define_method(:sleep) { |_seconds| }

  def self.connect
    reset
    original_adapter = Faraday.default_adapter
    original_env = ENV.to_h
    Faraday.default_adapter = :fake_app_store_connect
    ENV.update('APP_STORE_CONNECT_KEY_ID' => 'key-id', 'APP_STORE_CONNECT_ISSUER_ID' => 'issuer-id',
               'APP_STORE_CONNECT_API_KEY' => OpenSSL::PKey::EC.generate('prime256v1').to_pem)
    yield
  ensure
    Faraday.default_adapter = original_adapter
    ENV.replace(original_env)
  end
end
