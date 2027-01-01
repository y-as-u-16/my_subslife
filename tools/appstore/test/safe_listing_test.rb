require_relative 'test_helper'
require_relative '../sync_text'
require_relative '../sync_screenshots'
require_relative 'fake_app_store_connect'
require_relative 'fake_listing'

# 掲載文と画像の登録が、どの段階で失敗しても、Apple のエラー文を出さずに状態とやり直し方を示すか。
class SafeListingTest < Minitest::Test
  include AppStoreTestHelper

  MARKER = 'APPLE-DETAIL'.freeze
  APPLE_ERROR = { errors: [{ title: MARKER, detail: "Team ID: '#{MARKER}'" }] }.freeze
  AGREEMENT = { errors: [{ code: 'FORBIDDEN.REQUIRED_AGREEMENTS_MISSING_OR_EXPIRED', detail: MARKER }] }.freeze
  FAILURES = {
    'key' => [[401, APPLE_ERROR], /鍵が受け付けられませんでした/],
    'permission' => [[403, APPLE_ERROR], { get: /鍵に、読み取る権限がありません/, write: /鍵に、書き込む権限がありません/ }],
    'agreement' => [[403, AGREEMENT], /契約に、同意が要るもの/],
    'refused' => [[409, APPLE_ERROR], { get: /読み取れませんでした（Spaceship::UnexpectedResponse）/,
                                        write: /登録できませんでした（Spaceship::UnexpectedResponse）/ }],
    'server' => [[500, APPLE_ERROR], /（Spaceship::InternalServerError）/],
    'network' => [-> { raise Faraday::ConnectionFailed, MARKER }, /通信できませんでした（Faraday::ConnectionFailed）/],
    'unexpected' => [-> { raise MARKER }, /（RuntimeError）/]
  }.freeze
  NOTHING = /何も変えていません/

  APP_TEXTS = %r{/appInfoLocalizations}
  VERSION_TEXTS = %r{/appStoreVersionLocalizations(/[^/]+)?\z}
  TEXT_STAGES = {
    'app' => [:get, %r{/apps\z}, 0, NOTHING],
    'version' => [:get, %r{/appStoreVersions\z}, 0, NOTHING],
    'app info' => [:get, %r{/appInfos\z}, 0, NOTHING],
    'app languages' => [:get, APP_TEXTS, 0, /既存の掲載文は変えていません/],
    'new app language' => [:post, APP_TEXTS, 0, /既存の掲載文は変えていません/],
    'version languages' => [:get, VERSION_TEXTS, 0, /既存の掲載文は変えていません/],
    'new version language' => [:post, VERSION_TEXTS, 0, /既存の掲載文は変えていません/],
    'destinations' => [:get, APP_TEXTS, 1, /既存の掲載文は変えていません/],
    'first text' => [:patch, APP_TEXTS, 0, /登録が済んだもの: なし\n途中のもの: ja のアプリ名など/],
    'third text' => [:patch, VERSION_TEXTS, 0, /登録が済んだもの: ja のアプリ名など、en-US のアプリ名など\n途中のもの: ja の説明文など/],
    'read back' => [:get, APP_TEXTS, 2, /すべて送りましたが、.*確かめられていません/]
  }.freeze

  IMAGE_STAGES = {
    'app' => [:get, %r{/apps\z}, 0, NOTHING],
    'version' => [:get, %r{/appStoreVersions\z}, 0, NOTHING],
    'languages' => [:get, VERSION_TEXTS, 0, NOTHING],
    'old images' => [:get, %r{/appScreenshotSets\z}, 0, NOTHING],
    'delete' => [:delete, %r{/appScreenshots/}, 0, /入れ替えが済んだもの: なし\n途中のもの: iPhone 6\.9 インチ（ja）/],
    'reserve' => [:post, %r{/appScreenshots\z}, 0, /途中のもの: iPhone 6\.9 インチ（ja）.*画像が無いか、足りない/],
    'finish' => [:patch, %r{/appScreenshots/}, 0, /途中のもの: iPhone 6\.9 インチ（ja）/],
    'second set' => [:delete, %r{/appScreenshots/}, 1,
                     /済んだもの: iPhone 6\.9 インチ（ja）\n途中のもの: iPhone 6\.9 インチ（en-US）.*\nまだ変えていないもの: iPad 13 インチ（ja）、iPad 13 インチ（en-US）/]
  }.freeze

  # 無限に送り直す形に壊れると、失敗にならずに止まり続ける。
  def setup
    @watchdog = Thread.new do
      sleep 60
      STDERR.puts "#{name} が終わりません。"
      exit!(1)
    end
  end

  def teardown = @watchdog.kill

  def expected(reason, method)
    reason.is_a?(Hash) ? reason.fetch(method == :get ? :get : :write) : reason
  end

  def connect(listing)
    FakeAppStoreConnect.connect do
      FakeAppStoreConnect.versions = [%w[1.2.0 PREPARE_FOR_SUBMISSION]]
      FakeAppStoreConnect.listing = listing
      ENV['SPACESHIP_SCREENSHOT_UPLOAD_TIMEOUT'] = '0'
      with_stubs([[AppStore, :expected_version, '1.2.0'], [Spaceship::ConnectAPI::AppScreenshot, :sleep, nil]]) { yield }
    end
  end

  def register_text(listing) = connect(listing) { StoreText.run }

  def replace_images(**options)
    Screenshots.run(Screenshots.all_devices, confirmed: true, timeout: 0, interval: 0, **options)
  end

  def register_images(listing, **options) = connect(listing) { replace_images(**options) }

  def failed_message(&block)
    error = nil
    output, message = capture_io { error = assert_raises(SystemExit, &block) }
    refute_predicate error, :success?
    refute_match(/#{MARKER}|\.rb:\d+/, output + message)
    refute_match(/完了しました|に登録した項目/, output)
    message
  end

  def test_registers_texts_and_images_through_the_real_client
    listing = FakeListing.new(locales: %w[ja])
    output, message = capture_io { register_text(listing) }
    assert_empty message
    assert_equal %w[ja en-US], listing.texts.fetch('appInfoLocalizations').keys
    assert_match(/✓ en-US に登録した項目: description/, output)

    listing = FakeListing.new
    output, message = capture_io { register_images(listing) }
    assert_empty message
    assert_match(/✓ 05-analytics\.png\n完了しました。\n\z/, output)
    assert_equal Screenshots.image_paths(Screenshots.device('ipad', 'ja')).map { |path| File.basename(path) },
                 listing.file_names('ja', 'APP_IPAD_PRO_3GEN_129')
  end

  def test_hides_the_message_from_apple_at_every_stage_of_the_texts
    TEXT_STAGES.each do |stage, (method, pattern, skip, state)|
      FAILURES.each do |name, (response, reason)|
        listing = FakeListing.new(locales: %w[ja])
        listing.fail_on(method, pattern, response, skip: skip)
        message = failed_message { register_text(listing) }
        assert_match(expected(reason, method), message, "#{stage}: #{name}")
        assert_match(state, message, "#{stage}: #{name}")
        assert_match(/もう一度|やり直し/, message, "#{stage}: #{name}")
        assert_empty listing.log, stage if state == NOTHING
      end
    end
  end

  def test_hides_the_message_from_apple_at_every_stage_of_the_images
    IMAGE_STAGES.each do |stage, (method, pattern, skip, state)|
      FAILURES.each do |name, (response, reason)|
        listing = FakeListing.new
        listing.fail_on(method, pattern, response, skip: skip)
        message = failed_message { register_images(listing) }
        assert_match(expected(reason, method), message, "#{stage}: #{name}")
        assert_match(state, message, "#{stage}: #{name}")
        assert_match(/もう一度|やり直し/, message, "#{stage}: #{name}")
        assert_empty listing.log, stage if state == NOTHING
      end
    end
  end

  def test_hides_the_reason_when_apple_cannot_process_an_image
    listing = FakeListing.new
    listing.image_state = { 'state' => 'FAILED', 'errors' => [{ 'code' => MARKER, 'description' => MARKER }] }
    message = failed_message { register_images(listing) }
    assert_match(/画像の大きさ・形式/, message)
    assert_match(/画像が無いか、足りない/, message)
  end

  def test_creates_a_missing_place_for_the_images
    listing = FakeListing.new
    listing.images.delete('ja:APP_IPHONE_67')
    capture_io { register_images(listing) }
    assert_equal 5, listing.file_names('ja', 'APP_IPHONE_67').size

    listing = FakeListing.new
    listing.images.delete('ja:APP_IPHONE_67')
    listing.fail_on(:post, %r{/appScreenshotSets\z}, [403, APPLE_ERROR])
    assert_match(/書き込む権限がありません.*画像が無いか、足りない/m, failed_message { register_images(listing) })
  end

  def test_keeps_the_state_when_a_deletion_is_not_reflected
    listing = FakeListing.new
    listing.fail_on(:delete, %r{/appScreenshots/}, [200, {}])
    message = failed_message { register_images(listing) }
    assert_match(/削除がまだ反映されていません.*途中のもの: iPhone 6\.9 インチ（ja）/m, message)
    refute_match(/SystemExit/, message)
  end

  def test_keeps_the_state_when_the_texts_read_back_differently
    listing = FakeListing.new
    listing.fail_on(:patch, VERSION_TEXTS, [200, { data: { type: 'appStoreVersionLocalizations', id: 'ja', attributes: {} } }])
    message = failed_message { register_text(listing) }
    assert_match(/登録後の内容がファイルと違います.*確かめられていません/m, message)
    refute_match(/SystemExit/, message)
  end

  def test_suggests_checking_the_contents_only_when_apple_refused_them
    { 409 => true, 500 => false }.each do |status, refused|
      listing = FakeListing.new
      listing.fail_on(:patch, VERSION_TEXTS, [status, APPLE_ERROR])
      assert_equal refused, failed_message { register_text(listing) }.include?(StoreText::CHECK_CONTENTS)

      listing = FakeListing.new
      listing.fail_on(:post, %r{/appScreenshots\z}, [status, APPLE_ERROR])
      assert_equal refused, failed_message { register_images(listing) }.include?(Screenshots::REFUSED)
    end
  end

  def test_hides_the_message_from_apple_even_when_the_hint_fails
    message = failed_message do
      StoreErrors.with_safe_errors(refused: ->(_) { raise 'hint' }) { raise Spaceship::UnexpectedResponse, MARKER }
    end
    assert_match(/登録できませんでした（Spaceship::UnexpectedResponse）/, message)
  end

  def test_hides_the_message_of_errors_that_are_not_standard
    message = failed_message { StoreErrors.with_safe_errors { raise NotImplementedError, MARKER } }
    assert_match(/（NotImplementedError）/, message)
  end

  def test_waits_longer_than_fastlane_but_shorter_than_the_job
    assert_includes (20 * 60 + 1)...(45 * 60), Screenshots::UPLOAD_TIMEOUT_SECONDS
  end

  def test_running_again_after_a_failure_replaces_every_image
    listing = FakeListing.new
    listing.fail_on(:post, %r{/appScreenshots\z}, [409, APPLE_ERROR], skip: 2)
    failed_message { register_images(listing) }
    assert_equal 2, listing.file_names('ja', 'APP_IPHONE_67').size

    listing.failures = []
    capture_io { register_images(listing) }
    assert_equal 5, listing.file_names('ja', 'APP_IPHONE_67').size
  end

  def test_points_to_the_file_that_apple_refused
    { 'name' => %r{ja/name\.txt.*アプリ名が、ほかのアプリと重なって}m, 'privacyPolicyUrl' => %r{ja/privacy_url\.txt} }.each do |attribute, hint|
      listing = FakeListing.new
      error = { errors: [{ title: MARKER, source: { pointer: "/data/attributes/#{attribute}" } }] }
      listing.fail_on(:patch, APP_TEXTS, [409, error])
      assert_match(hint, failed_message { register_text(listing) })
    end
  end

  def test_suspects_the_name_when_a_new_language_is_refused
    listing = FakeListing.new(locales: %w[ja])
    listing.fail_on(:post, APP_TEXTS, [409, APPLE_ERROR])
    message = failed_message { register_text(listing) }
    assert_match(%r{アプリ名が、ほかのアプリと重なって.*en-US/name\.txt}m, message)
  end

  def test_hides_the_details_when_sending_an_image_fails
    { [500, APPLE_ERROR] => /（RuntimeError）.*送る途中で失敗/,
      FAILURES.dig('network', 0) => /（Timeout::Error）。画像 1 枚の登録が、時間内に/ }.each do |response, reason|
      listing = FakeListing.new
      listing.fail_on(:put, %r{/file\z}, response)
      message = failed_message { register_images(listing, upload_timeout: response.is_a?(Array) ? 30 : 0.5) }
      assert_match(reason, message)
      assert_match(/途中のもの: iPhone 6\.9 インチ（ja）.*画像が無いか、足りない/, message)
    end
  end

  def test_stops_when_the_processing_never_ends
    listing = FakeListing.new
    listing.image_state = { 'state' => 'UPLOAD_COMPLETE' }
    assert_match(/（Timeout::Error）/, failed_message { register_images(listing, upload_timeout: 0.5) })
  end

  def test_says_nothing_was_changed_when_the_key_is_missing
    [-> { StoreText.run }, -> { replace_images }].each do |action|
      message = failed_message do
        connect(FakeListing.new) do
          ENV['APP_STORE_CONNECT_KEY_ID'] = ''
          action.call
        end
      end
      assert_match(/鍵がありません: APP_STORE_CONNECT_KEY_ID.*何も変えていません/m, message)
      assert_empty FakeAppStoreConnect.requests
    end
  end

  # Ruby は、捕まえていない例外を表示するとき、その元になった例外の文も出す。
  def test_hides_the_message_from_apple_when_stopped_while_waiting
    [Interrupt.new, SignalException.new('TERM')].each do |signal|
      listing = FakeListing.new
      listing.fail_on(:post, %r{/appScreenshots\z}, [409, APPLE_ERROR])
      message = failed_message do
        connect(listing) do
          with_stubs([[Spaceship::ConnectAPI::AppScreenshot, :sleep, ->(_) { raise signal }]]) do
            replace_images
          end
        end
      end
      assert_match(/途中で止められました.*画像が無いか、足りない/m, message)
    end
  end
end
