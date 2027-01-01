# App Store Connect の掲載文（日本語と英語）を、リポジトリの文に置き換える。公開前のバージョンだけが対象。
#
# fastlane の deliver は、文章だけを送る指定でも段階的リリースの設定を消すため使わない。
# 使い方は docs/STORE_TEXT.md。
require_relative 'app_store'
require_relative 'store_errors'

module StoreText
  Field = Struct.new(:file, :attribute, :limit, :required, keyword_init: true)
  Destination = Struct.new(:label, :localization, :texts, :fields)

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
  RETRY = '原因を直してから、もう一度行えば、すべて登録し直せます。'.freeze
  ONLY_LANGUAGES_ADDED = "既存の掲載文は変えていません。足りない言語の欄は、できている場合があります。#{RETRY}".freeze
  NOT_CONFIRMED = "掲載文はすべて送りましたが、ファイルと同じになったことを確かめられていません。#{RETRY}".freeze
  CHECK_CONTENTS = '文の内容と、バージョンの状態を、App Store Connect の画面で確かめてください。'.freeze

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

  # エラー文そのものは出さず、そこに書かれた項目の名前だけを、こちらのファイル名に直して使う。
  def refused_files(error, fields)
    fields.select do |field|
      name = field.attribute.gsub(/_(\w)/) { $1.upcase }
      error.message.to_s.match?(%r{/data/attributes/#{name}\b})
    end.map(&:file)
  end

  def name_hint(locale)
    "アプリ名が、ほかのアプリと重なっている場合があります。#{locale}/name.txt を変えてください。"
  end

  def refusal_hint(error, locale, fields)
    return unless error.is_a?(Spaceship::UnexpectedResponse)

    files = refused_files(error, fields)
    return CHECK_CONTENTS if files.empty?

    "断られたファイル: #{files.map { |file| "#{locale}/#{file}" }.join(', ')}。#{name_hint(locale) if files.include?('name.txt')}"
  end

  def connect
    StoreErrors.with_safe_errors(state: StoreErrors::NOTHING_CHANGED) do
      AppStore.connect!
      app = AppStore.find_app
      version = AppStore.editable_version(app)
      [version, app.fetch_edit_app_info || abort(NO_APP_INFO)]
    end
  end

  def add_missing_app_locales(app_info, app_texts)
    add_missing_locales(app_info.get_app_info_localizations) do |locale|
      refused = ->(error) { name_hint(locale) if error.is_a?(Spaceship::UnexpectedResponse) }
      StoreErrors.with_safe_errors(refused: refused) do
        app_info.create_app_info_localization(attributes: { locale: locale, name: app_texts[locale].fetch('name') })
      end
    end
  end

  def add_missing_version_locales(version)
    add_missing_locales(version.get_app_store_version_localizations) do |locale|
      StoreErrors.with_safe_errors(refused: ->(error) { refusal_hint(error, locale, []) }) do
        version.create_app_store_version_localization(attributes: { locale: locale })
      end
    end
  end

  def destinations(version, app_info, version_texts, app_texts)
    app_targets = targets(app_texts, app_info.get_app_info_localizations)
    version_targets = targets(version_texts, version.get_app_store_version_localizations)
    app_targets.map { |item, texts| Destination.new("#{item.locale} のアプリ名など", item, texts, APP_FIELDS) } +
      version_targets.map { |item, texts| Destination.new("#{item.locale} の説明文など", item, texts, VERSION_FIELDS) }
  end

  def update_state(done, current)
    "登録が済んだもの: #{done.empty? ? 'なし' : done.map(&:label).join('、')}\n" \
      "途中のもの: #{current.label}（変わっている場合もあります）\n残りは変えていません。#{RETRY}"
  end

  def update_all(items)
    items.each_with_index do |item, index|
      refused = ->(error) { refusal_hint(error, item.localization.locale, item.fields) }
      StoreErrors.with_safe_errors(state: update_state(items.first(index), item), refused: refused) do
        item.localization.update(attributes: item.texts)
      end
    end
  end

  def run(root: ROOT)
    found = problems(root)
    abort("掲載文に直すところがあるため、何も登録していません。\n#{found.join("\n")}") if found.any?

    version_texts = AppStore::LOCALES.to_h { |locale| [locale, load_texts(root, locale, VERSION_FIELDS)] }
    app_texts = AppStore::LOCALES.to_h { |locale| [locale, load_texts(root, locale, APP_FIELDS)] }
    version, app_info = connect

    puts "バージョン #{version.version_string}（#{AppStore::LOCALES.join('、')}）の掲載文を登録します。"
    items = StoreErrors.with_safe_errors(state: ONLY_LANGUAGES_ADDED) do
      # アプリ名は、ほかのアプリと重なると断られる。何も書き換えないうちに分かるよう、先に作る。
      add_missing_app_locales(app_info, app_texts)
      add_missing_version_locales(version)
      # 登録先が足りないまま書き始めないよう、すべてそろっているかを先に確かめる。
      destinations(version, app_info, version_texts, app_texts)
    end
    update_all(items)

    StoreErrors.with_safe_errors(state: NOT_CONFIRMED) do
      destinations(version, app_info, version_texts, app_texts).each { |item| verify!(item.localization, item.texts) }
    end
    report(version_texts, app_texts)
  end
end

StoreText.run if $PROGRAM_NAME == __FILE__
