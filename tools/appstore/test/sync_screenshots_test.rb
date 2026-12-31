require_relative 'test_helper'
require_relative '../sync_screenshots'

class SyncScreenshotsTest < Minitest::Test
  include AppStoreTestHelper

  def device_with(images)
    Dir.mktmpdir do |directory|
      images.each { |name, content| File.binwrite(File.join(directory, name), content) }
      yield Screenshots::Device.new(label: 'iPad 13 インチ', directory: directory, size: [2064, 2752])
    end
  end

  def png(width, height)
    Screenshots::PNG_SIGNATURE + [13].pack('N') + 'IHDR' + [width, height].pack('N2')
  end

  def test_returns_images_in_order
    device_with('02.png' => png(2064, 2752), '01.png' => png(2064, 2752)) do |device|
      assert_equal %w[01.png 02.png], Screenshots.local_files(device).map { |path| File.basename(path) }
    end
  end

  def test_stops_when_an_image_is_for_another_device
    device_with('01.png' => png(2064, 2752), '02.png' => png(1320, 2868)) do |device|
      assert_aborts(/大きさ.*02\.png/) { Screenshots.local_files(device) }
    end
  end

  def test_stops_when_a_file_is_not_a_png
    ['', 'not a png' * 10, png(2064, 2752).byteslice(0, 20)].each do |content|
      device_with('01.png' => content) { |device| assert_aborts(/01\.png/) { Screenshots.local_files(device) } }
    end
  end

  def test_stops_when_there_are_no_images
    device_with({}) { |device| assert_aborts(/画像がありません/) { Screenshots.local_files(device) } }
  end

  Image = Struct.new(:file_name, :owner) do
    def delete! = owner.remove(self)
  end

  class FakeSet
    attr_reader :screenshot_display_type, :app_screenshots, :log

    def initialize(type, names, log, deletes: true, uploads: true)
      @screenshot_display_type = type
      @app_screenshots = names.map { |name| Image.new(name, self) }
      @log = log
      @deletes = deletes
      @uploads = uploads
    end

    def remove(image)
      log << [:delete, screenshot_display_type]
      @app_screenshots -= [image] if @deletes
    end

    def upload_screenshot(path:, **)
      log << [:upload, screenshot_display_type]
      @app_screenshots += [Image.new(File.basename(path), self)] if @uploads
    end
  end

  Localization = Struct.new(:locale, :get_app_screenshot_sets)
  Version = Struct.new(:version_string, :get_app_store_version_localizations)

  # 差し替えないと、確認を求める形に壊れたときに、本物の入力を待って止まり続ける。
  def with_stdin(answer)
    original = $stdin
    $stdin = StringIO.new(answer)
    yield
  ensure
    $stdin = original
  end

  def replace_ipad_images(answer, locale: 'ja', confirmed: false, **set_options)
    log = []
    iphone = FakeSet.new('APP_IPHONE_67', ['old.png'], log)
    ipad = FakeSet.new('APP_IPAD_PRO_3GEN_129', ['old.png'], log, **set_options)
    others = [FakeSet.new('APP_IPAD_PRO_3GEN_129', ['old.png'], [])]
    localizations = AppStore::LOCALES.map { |name| Localization.new(name, name == locale ? [iphone, ipad] : others) }
    version = Version.new('1.0.8', localizations)
    device_with('01.png' => png(2064, 2752)) do |device|
      device.display_type = 'APP_IPAD_PRO_3GEN_129'
      device.locale = locale
      with_stubs([[AppStore, :connect!, nil], [AppStore, :find_app, nil], [AppStore, :editable_version, version]]) do
        with_stdin(answer) { yield -> { Screenshots.run([device], confirmed: confirmed, timeout: 0, interval: 0) }, log, others }
      end
    end
  end

  def test_changes_nothing_without_yes
    ["no\n", "\n", '', "y\n"].each do |answer|
      replace_ipad_images(answer) do |action, log|
        assert_aborts(/中止しました/, &action)
        assert_empty log
      end
    end
  end

  def test_replaces_without_asking_when_already_confirmed
    replace_ipad_images('', confirmed: true) do |action, log|
      output, = capture_io(&action)
      refute_match(/yes と入力/, output)
      assert_match(/ja.*1 枚を消し、次の 1 枚に置き換えます.*01\.png/m, output)
      assert_equal [[:delete, 'APP_IPAD_PRO_3GEN_129'], [:upload, 'APP_IPAD_PRO_3GEN_129']], log
    end
  end

  def image_name(locale, display_type) = "#{locale}-#{display_type}.png"

  def replace_all_images(locales: AppStore::LOCALES, missing: nil)
    log = []
    version = Version.new('1.0.8', locales.map do |locale|
      Localization.new(locale, Screenshots::DEVICES.values.map { |spec| FakeSet.new(spec[:display_type], ['old.png'], log) })
    end)
    Dir.mktmpdir do |root|
      devices = Screenshots.parse(%w[all --yes]).first.each do |device|
        device.directory = File.join(root, device.locale, device.display_type)
        FileUtils.mkdir_p(device.directory)
        next if [device.display_type, device.locale] == missing

        File.binwrite(File.join(device.directory, image_name(device.locale, device.display_type)), png(*device.size))
      end
      with_stubs([[AppStore, :connect!, nil], [AppStore, :find_app, nil], [AppStore, :editable_version, version]]) do
        with_stdin('') { yield -> { Screenshots.run(devices, confirmed: true, timeout: 0, interval: 0) }, log, version }
      end
    end
  end

  def test_replaces_every_device_and_language_at_once
    replace_all_images do |action, _, version|
      capture_io(&action)
      version.get_app_store_version_localizations.each do |localization|
        localization.get_app_screenshot_sets.each do |set|
          assert_equal [image_name(localization.locale, set.screenshot_display_type)], set.app_screenshots.map(&:file_name)
        end
      end
    end
  end

  def test_deletes_nothing_when_one_of_the_sets_has_no_images
    replace_all_images(missing: %w[APP_IPAD_PRO_3GEN_129 en-US]) do |action, log|
      assert_aborts(/画像がありません/, &action)
      assert_empty log
    end
  end

  def test_deletes_nothing_when_one_of_the_languages_is_not_registered
    replace_all_images(locales: %w[ja]) do |action, log|
      assert_aborts(/en-US がありません/, &action)
      assert_empty log
    end
  end

  def test_reads_the_targets_and_the_confirmation_from_the_arguments
    describe = ->(arguments) { Screenshots.parse(arguments)&.then { |devices, confirmed| [devices.size, confirmed] } }
    assert_equal [1, false], describe.call(%w[iphone ja])
    assert_equal [1, true], describe.call(%w[iphone ja --yes])
    assert_equal [4, false], describe.call(%w[all])
    assert_equal [4, true], describe.call(%w[all --yes])
    [[], %w[--yes], %w[iphone], %w[iphone fr], %w[all ja], %w[iphone ja --force]].each { |arguments| assert_nil describe.call(arguments) }
  end

  def test_asks_for_confirmation_unless_the_option_is_given
    calls = []
    with_stubs([[Screenshots, :run, ->(devices, confirmed:) { calls << [devices.size, confirmed] }]]) do
      Screenshots.main(%w[all])
      Screenshots.main(%w[all --yes])
      assert_aborts(/使い方/) { Screenshots.main(%w[all --force]) }
    end
    assert_equal [[4, false], [4, true]], calls
  end

  def test_images_in_this_repository_are_ready_to_register
    Screenshots.parse(%w[all]).first.each { |device| refute_empty Screenshots.local_files(device) }
  end

  def test_replaces_only_the_chosen_device
    replace_ipad_images("yes\n") do |action, log|
      capture_io(&action)
      assert_equal [[:delete, 'APP_IPAD_PRO_3GEN_129'], [:upload, 'APP_IPAD_PRO_3GEN_129']], log
    end
  end

  def test_replaces_only_the_chosen_language
    replace_ipad_images("yes\n", locale: 'en-US') do |action, log, others|
      output, = capture_io(&action)
      assert_match(/（en-US）/, output)
      assert_equal 2, log.size
      assert_equal [['old.png']], others.map { |set| set.app_screenshots.map(&:file_name) }
    end
  end

  def test_uses_a_folder_for_each_device_and_language
    folders = Screenshots::DEVICES.keys.product(AppStore::LOCALES).map { |name, locale| Screenshots.device(name, locale).directory }
    assert_equal %w[ja en-US ja/ipad en-US/ipad], (folders.map { |folder| folder.delete_prefix("#{Screenshots::ROOT}/") })
  end

  def test_does_not_accept_an_unknown_device_or_language
    assert_nil Screenshots.device('iphone', 'fr')
    assert_nil Screenshots.device('mac', 'ja')
  end

  def test_does_not_upload_until_the_deletion_is_visible
    replace_ipad_images("yes\n", deletes: false) do |action, log|
      assert_aborts(/削除がまだ反映されていません/, &action)
      assert_equal [[:delete, 'APP_IPAD_PRO_3GEN_129']], log
    end
  end

  def test_fails_when_an_image_is_missing_after_upload
    replace_ipad_images("yes\n", uploads: false) do |action, _|
      assert_aborts(/登録された画像がリポジトリと違います/, &action)
    end
  end
end
