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

  def replace_ipad_images(answer, locale: 'ja', **set_options)
    log = []
    iphone = FakeSet.new('APP_IPHONE_67', ['old.png'], log)
    ipad = FakeSet.new('APP_IPAD_PRO_3GEN_129', ['old.png'], log, **set_options)
    others = [FakeSet.new('APP_IPAD_PRO_3GEN_129', ['old.png'], [])]
    localizations = AppStore::LOCALES.map { |name| Localization.new(name, name == locale ? [iphone, ipad] : others) }
    version = Version.new('1.0.8', localizations)
    original_stdin = $stdin
    $stdin = StringIO.new(answer)
    device_with('01.png' => png(2064, 2752)) do |device|
      device.display_type = 'APP_IPAD_PRO_3GEN_129'
      device.locale = locale
      with_stubs([[AppStore, :connect!, nil], [AppStore, :find_app, nil], [AppStore, :editable_version, version]]) do
        yield -> { Screenshots.run(device, timeout: 0, interval: 0) }, log, others
      end
    end
  ensure
    $stdin = original_stdin
  end

  def test_changes_nothing_without_yes
    ["no\n", "\n", '', "y\n"].each do |answer|
      replace_ipad_images(answer) do |action, log|
        assert_aborts(/中止しました/, &action)
        assert_empty log
      end
    end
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
      assert_aborts(/登録された画像が手元と違います/, &action)
    end
  end
end
