require 'json'
require_relative 'fake_app_store_connect'

# 掲載文と画像の登録先。FakeAppStoreConnect に足して使い、選んだ通信だけを失敗させられる。
class FakeListing
  Failure = Struct.new(:method, :pattern, :skip, :response, keyword_init: true)

  UPLOAD_URL = 'https://upload.example/file'.freeze
  LOCALIZATION_LISTS = {
    %r{/appInfos/[^/]+/appInfoLocalizations\z} => 'appInfoLocalizations',
    %r{/appStoreVersions/[^/]+/appStoreVersionLocalizations\z} => 'appStoreVersionLocalizations'
  }.freeze

  attr_reader :texts, :images, :log
  attr_accessor :failures, :image_state, :before_response

  def initialize(locales: AppStore::LOCALES, old_images: %w[old.png])
    @texts = LOCALIZATION_LISTS.values.to_h { |type| [type, locales.to_h { |locale| [locale, { 'locale' => locale }] }] }
    @images = {}
    @log = []
    @failures = []
    @image_state = { 'state' => 'COMPLETE' }
    locales.product(Screenshots::DEVICES.values.map { |spec| spec[:display_type] }).each do |locale, display_type|
      images["#{locale}:#{display_type}"] = old_images.map { |name| image(name, 1) }
    end
  end

  def fail_on(method, pattern, response, skip: 0)
    self.failures += [Failure.new(method: method, pattern: pattern, skip: skip, response: response)]
  end

  # 受け持たない通信には nil を返し、FakeAppStoreConnect に任せる。
  def respond(method, url, body)
    path = url.path
    before_response&.call(method, path)
    failure = failure_for(method, path)
    return failure.respond_to?(:call) ? failure.call : failure if failure

    data = JSON.parse(body).fetch('data') if %i[post patch].include?(method)
    case [method, path]
    in [:get, _] then read(path)
    in [:put, '/file'] then [200, {}]
    in [:post | :patch | :delete, _] then write(method, path, data)
    end
  end

  def file_names(locale, display_type)
    images.fetch("#{locale}:#{display_type}").map { |item| item.fetch('fileName') }
  end

  private

  def failure_for(method, path)
    found = failures.find { |failure| failure.method == method && failure.pattern.match?(path) }
    return if found.nil?
    return found.response if found.skip.zero?

    found.skip -= 1
    nil
  end

  def read(path)
    _, type = LOCALIZATION_LISTS.find { |pattern, _| pattern.match?(path) }
    return [200, { data: texts.fetch(type).map { |locale, attributes| resource(type, locale, attributes) } }] if type

    case path
    when %r{/appStoreVersionLocalizations/([^/]+)/appScreenshotSets\z} then [200, set_list($1)]
    when %r{/appScreenshotSets/([^/]+)\z} then [200, set_body($1)]
    when %r{/appScreenshots/([^/]+)\z} then [200, { data: image_resource(find_image($1)) }]
    end
  end

  def write(method, path, data)
    log << [method, path]
    case [method, path]
    in [:post, %r{/(appInfoLocalizations|appStoreVersionLocalizations)\z}]
      store_text(data.fetch('type'), data.dig('attributes', 'locale'), data.fetch('attributes'))
    in [:patch, %r{/(appInfoLocalizations|appStoreVersionLocalizations)/}]
      store_text(data.fetch('type'), data.fetch('id'), data.fetch('attributes'))
    in [:post, %r{/appScreenshotSets\z}] then add_set(data)
    in [:post, %r{/appScreenshots\z}] then reserve(data)
    in [:patch, %r{/appScreenshots/([^/]+)\z}] then [200, { data: image_resource(find_image($1).merge!('assetDeliveryState' => image_state)) }]
    in [:delete, %r{/appScreenshots/([^/]+)\z}] then delete($1)
    end
  end

  def store_text(type, locale, attributes)
    texts.fetch(type)[locale] = { 'locale' => locale }.merge(texts.fetch(type).fetch(locale, {}), attributes)
    [200, { data: resource(type, locale, texts.fetch(type).fetch(locale)) }]
  end

  def add_set(data)
    locale = data.dig('relationships', 'appStoreVersionLocalization', 'data', 'id')
    key = "#{locale}:#{data.dig('attributes', 'screenshotDisplayType')}"
    images[key] = []
    [201, { data: set_resource(key) }]
  end

  def reserve(data)
    added = image(*data.fetch('attributes').values_at('fileName', 'fileSize'))
    images.fetch(data.dig('relationships', 'appScreenshotSet', 'data', 'id')) << added
    [201, { data: image_resource(added) }]
  end

  def delete(id)
    images.each_value { |items| items.reject! { |item| item.fetch('id') == id } }
    [200, {}]
  end

  def image(name, size)
    operation = { method: 'PUT', url: UPLOAD_URL, offset: 0, length: size, requestHeaders: [] }
    @next_id = @next_id.to_i + 1
    { 'id' => "image-#{@next_id}", 'fileName' => name, 'fileSize' => size, 'uploadOperations' => [operation],
      'assetDeliveryState' => { 'state' => 'AWAITING_UPLOAD' } }
  end

  def find_image(id)
    images.values.flatten.find { |item| item.fetch('id') == id }
  end

  def image_resource(item)
    resource('appScreenshots', item.fetch('id'), item.except('id'))
  end

  def set_resource(key)
    linked = images.fetch(key).map { |item| { type: 'appScreenshots', id: item.fetch('id') } }
    resource('appScreenshotSets', key, screenshotDisplayType: key.split(':').last)
      .merge(relationships: { appScreenshots: { data: linked } })
  end

  def set_list(locale)
    keys = images.keys.select { |key| key.start_with?("#{locale}:") }
    { data: keys.map { |key| set_resource(key) }, included: images.values_at(*keys).flatten.map { |item| image_resource(item) } }
  end

  def set_body(key)
    { data: set_resource(key), included: images.fetch(key).map { |item| image_resource(item) } }
  end

  def resource(type, id, attributes)
    { type: type, id: id, attributes: attributes }
  end
end
