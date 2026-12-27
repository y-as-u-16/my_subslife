require_relative 'test_helper'
require_relative '../sync_text'

class SyncTextTest < Minitest::Test
  include AppStoreTestHelper

  FIELDS = StoreText::VERSION_FIELDS + StoreText::APP_FIELDS

  class FakeLocalization
    attr_reader :locale

    def initialize(locale, log, accepts: true)
      @locale = locale
      @log = log
      @accepts = accepts
      @texts = {}
    end

    def update(attributes:)
      @log << [:update, locale, attributes.keys]
      @texts = @texts.merge(attributes) if @accepts
    end

    FIELDS.each { |field| define_method(field.attribute) { @texts[field.attribute] } }
  end

  # バージョンとアプリ情報の、どちらの代わりにもなる。
  class FakeOwner
    attr_reader :localizations

    def initialize(locales, log, accepts: true)
      @log = log
      @accepts = accepts
      @localizations = locales.map { |locale| FakeLocalization.new(locale, log, accepts: accepts) }
    end

    def version_string = '1.1.0'
    def get_app_store_version_localizations = localizations
    def get_app_info_localizations = localizations
    def create_app_store_version_localization(attributes:) = create(:version, attributes)
    def create_app_info_localization(attributes:) = create(:app, attributes)

    def create(kind, attributes)
      @log << [:create, kind, attributes]
      @localizations += [FakeLocalization.new(attributes.fetch(:locale), @log, accepts: @accepts)]
    end
  end

  FakeApp = Struct.new(:fetch_edit_app_info)

  def write_files(root)
    AppStore::LOCALES.product(FIELDS.select(&:required)).each do |locale, field|
      FileUtils.mkdir_p(File.join(root, locale))
      File.write(File.join(root, locale, field.file), "#{locale} #{field.attribute}\n")
    end
  end

  def run_with(locales: %w[ja en-US], accepts: true)
    log = []
    version = FakeOwner.new(locales, log, accepts: accepts)
    app_info = FakeOwner.new(locales, log, accepts: accepts)
    Dir.mktmpdir do |root|
      write_files(root)
      with_stubs([[AppStore, :connect!, nil], [AppStore, :find_app, FakeApp.new(app_info)],
                  [AppStore, :editable_version, version]]) do
        yield -> { StoreText.run(root: root) }, log, root, version, app_info
      end
    end
  end

  def test_registers_each_language_from_its_own_files
    run_with do |action, log, _, version, app_info|
      capture_io(&action)
      assert_equal ['ja description', 'en-US description'], version.localizations.map(&:description)
      assert_equal ['ja name', 'en-US name'], app_info.localizations.map(&:name)
      assert_empty(log.select { |entry| entry.first == :create })
    end
  end

  def test_adds_a_missing_language_before_changing_any_text
    run_with(locales: %w[ja]) do |action, log, _, version|
      capture_io(&action)
      assert_equal [[:create, :app, { locale: 'en-US', name: 'en-US name' }], [:create, :version, { locale: 'en-US' }]],
                   log.first(2)
      assert_equal 'en-US keywords', version.localizations.last.keywords
    end
  end

  def test_changes_nothing_when_one_language_has_a_problem
    run_with do |action, log, root|
      File.write(File.join(root, 'en-US', 'subtitle.txt'), 'a' * 31)
      File.write(File.join(root, 'ja', 'keywords.txt'), "\n")
      File.delete(File.join(root, 'en-US', 'privacy_url.txt'))
      assert_aborts(%r{ja/keywords\.txt が空.*en-US/subtitle\.txt が 31 字.*en-US/privacy_url\.txt がありません}m, &action)
      assert_empty log
    end
  end

  def test_reports_optional_files_that_are_missing
    run_with do |action, _, root|
      File.write(File.join(root, 'ja', 'promotional_text.txt'), 'お知らせ')
      output, = capture_io(&action)
      assert_equal 1, output.scan('変えていない項目: promotional_text').size
    end
  end

  def test_fails_when_the_text_is_not_saved
    run_with(accepts: false) { |action, *| assert_aborts(/登録後の内容がファイルと違います（ja）/, &action) }
  end

  def test_texts_in_this_repository_are_within_the_limits
    assert_empty StoreText.problems(StoreText::ROOT)
  end
end
