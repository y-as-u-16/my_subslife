# App Store Connect の掲載文（日本語と英語）を、リポジトリの文に置き換える。公開前のバージョンだけが対象。
#
# fastlane の deliver は、文章だけを送る指定でも段階的リリースの設定を消すため使わない。
# 使い方は docs/STORE_TEXT.md。
require_relative 'app_store'

module StoreText
  Field = Struct.new(:file, :attribute, :limit, :required, keyword_init: true)

  ROOT = File.expand_path('../../frontend/ios/fastlane/metadata', __dir__).freeze
  VERSION_FIELDS = [
    Field.new(file: 'description.txt', attribute: 'description', limit: 4000, required: true),
    Field.new(file: 'release_notes.txt', attribute: 'whats_new', limit: 4000, required: true),
    Field.new(file: 'keywords.txt', attribute: 'keywords', limit: 100, required: true),
    Field.new(file: 'promotional_text.txt', attribute: 'promotional_text', limit: 170, required: false),
    Field.new(file: 'support_url.txt', attribute: 'support_url', limit: nil, required: true),
    Field.new(file: 'marketing_url.txt', attribute: 'marketing_url', limit: nil, required: true)
  ].freeze
  APP_FIELDS = [
    Field.new(file: 'name.txt', attribute: 'name', limit: 30, required: true),
    Field.new(file: 'subtitle.txt', attribute: 'subtitle', limit: 30, required: true),
    Field.new(file: 'privacy_url.txt', attribute: 'privacy_policy_url', limit: nil, required: true)
  ].freeze

  NO_APP_INFO = 'アプリ名とサブタイトルを編集できる状態ではありません。'.freeze

  module_function

  def read_text(directory, field)
    path = File.join(directory, field.file)
    File.read(path, encoding: 'UTF-8').strip if File.exist?(path)
  end

  def problem_in(field, text)
    return (field.required ? "#{field.file} がありません。" : nil) if text.nil?
    return "#{field.file} が空です。" if text.empty?
    return if field.limit.nil? || text.length <= field.limit

    "#{field.file} が #{text.length} 字あります（上限 #{field.limit} 字）。"
  end

  def problems(root)
    AppStore::LOCALES.product(VERSION_FIELDS + APP_FIELDS).filter_map do |locale, field|
      problem = problem_in(field, read_text(File.join(root, locale), field))
      "#{locale}/#{problem}" if problem
    end
  end

  def load_texts(root, locale, fields)
    fields.to_h { |field| [field.attribute, read_text(File.join(root, locale), field)] }.compact
  end

  def add_missing_locales(localizations)
    (AppStore::LOCALES - localizations.map(&:locale)).each do |locale|
      yield locale
      puts "✓ #{locale} の欄を作りました。"
    end
  end

  def verify!(localization, texts)
    different = texts.reject { |attribute, text| localization.public_send(attribute).to_s.strip == text }
    return if different.empty?

    abort("登録後の内容がファイルと違います（#{localization.locale}）: #{different.keys.join(', ')}")
  end

  def targets(texts_by_locale, localizations)
    texts_by_locale.to_h { |locale, texts| [AppStore.in_locale(localizations, locale), texts] }
  end

  def report(version_texts, app_texts)
    AppStore::LOCALES.each do |locale|
      registered = version_texts[locale].keys + app_texts[locale].keys
      untouched = (VERSION_FIELDS + APP_FIELDS).map(&:attribute) - registered
      puts "✓ #{locale} に登録した項目: #{registered.join(', ')}"
      puts "- ファイルが無いため変えていない項目: #{untouched.join(', ')}" if untouched.any?
    end
  end

  def run(root: ROOT)
    found = problems(root)
    abort("掲載文に直すところがあるため、何も登録していません。\n#{found.join("\n")}") if found.any?

    version_texts = AppStore::LOCALES.to_h { |locale| [locale, load_texts(root, locale, VERSION_FIELDS)] }
    app_texts = AppStore::LOCALES.to_h { |locale| [locale, load_texts(root, locale, APP_FIELDS)] }

    AppStore.connect!
    app = AppStore.find_app
    version = AppStore.editable_version(app)
    app_info = app.fetch_edit_app_info || abort(NO_APP_INFO)
    fetch_version = -> { version.get_app_store_version_localizations }
    fetch_app = -> { app_info.get_app_info_localizations }

    puts "バージョン #{version.version_string}（#{AppStore::LOCALES.join('、')}）の掲載文を登録します。"
    # アプリ名は、ほかのアプリと重なると断られる。何も書き換えないうちに分かるよう、先に作る。
    add_missing_locales(fetch_app.call) do |locale|
      app_info.create_app_info_localization(attributes: { locale: locale, name: app_texts[locale].fetch('name') })
    end
    add_missing_locales(fetch_version.call) do |locale|
      version.create_app_store_version_localization(attributes: { locale: locale })
    end

    # 登録先が足りないまま書き始めないよう、すべてそろっているかを先に確かめる。
    destinations = targets(app_texts, fetch_app.call).to_a + targets(version_texts, fetch_version.call).to_a
    destinations.each { |localization, texts| localization.update(attributes: texts) }

    targets(app_texts, fetch_app.call).each { |localization, texts| verify!(localization, texts) }
    targets(version_texts, fetch_version.call).each { |localization, texts| verify!(localization, texts) }
    report(version_texts, app_texts)
  end
end

StoreText.run if $PROGRAM_NAME == __FILE__
