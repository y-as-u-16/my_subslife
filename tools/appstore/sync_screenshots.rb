# App Store Connect の選んだ端末と言語の掲載画像を、リポジトリの画像に置き換える。公開前のバージョンだけが対象。
#
# fastlane の deliver は、削除が反映される前にアップロードして二重に登録することがあるため使わない。
# 使い方は docs/SCREENSHOTS.md。
require 'timeout'
require_relative 'app_store'
require_relative 'store_errors'

module Screenshots
  Device = Struct.new(:label, :display_type, :locale, :directory, :size, keyword_init: true)

  ROOT = File.expand_path('../../frontend/ios/fastlane/screenshots', __dir__).freeze
  DEVICES = {
    'iphone' => { label: 'iPhone 6.9 インチ', display_type: 'APP_IPHONE_67', size: [1320, 2868] },
    'ipad' => { label: 'iPad 13 インチ', display_type: 'APP_IPAD_PRO_3GEN_129', size: [2064, 2752], folder: 'ipad' }
  }.freeze
  DELETE_TIMEOUT_SECONDS = 120
  POLL_INTERVAL_SECONDS = 5
  # fastlane は、通信が切れると上限なしで送り直し、処理の終わりも待ち続ける。登録枠を待つ 20 分より長くする。
  UPLOAD_TIMEOUT_SECONDS = 25 * 60
  CONFIRMED_OPTION = '--yes'.freeze
  PNG_SIGNATURE = "\x89PNG\r\n\x1A\n".b.freeze

  REFUSED = '画像の入れ替えを断られたか、送る途中で失敗しました。時間をおいてやり直し、続くときは、' \
            'App Store Connect の画面で、画像の大きさ・形式とバージョンの状態を確かめてください。'.freeze
  TOO_SLOW = '画像 1 枚の登録が、時間内に終わりませんでした。通信か Apple の処理が止まっています。時間をおいてやり直してください。'.freeze

  module_function

  def device(name, locale)
    return unless DEVICES.key?(name) && AppStore::LOCALES.include?(locale)

    spec = DEVICES.fetch(name)
    Device.new(**spec.except(:folder), locale: locale, directory: File.join(ROOT, locale, *spec[:folder]))
  end

  def all_devices
    DEVICES.keys.product(AppStore::LOCALES).map { |name, locale| device(name, locale) }
  end

  def parse(arguments)
    options, targets = arguments.partition { |argument| argument.start_with?('--') }
    return unless (options - [CONFIRMED_OPTION]).empty?

    devices = targets == ['all'] ? all_devices : [targets.size == 2 ? device(*targets) : nil]
    [devices, options.any?] if devices.all?
  end

  def png_size(path)
    header = File.binread(path, 24).to_s
    header.start_with?(PNG_SIGNATURE) && header.bytesize == 24 ? header.byteslice(16, 8).unpack('N2') : nil
  end

  def image_paths(device)
    Dir.glob(File.join(device.directory, '*.png')).sort
  end

  def files_problem(device)
    files = image_paths(device)
    return "#{device.directory} に画像がありません。先に docs/SCREENSHOTS.md の手順で作ってください。" if files.empty?

    wrong = files.reject { |path| png_size(path) == device.size }
    return if wrong.empty?

    "#{device.label}の大きさ（#{device.size.join('×')}）でない画像があります: #{wrong.map { |path| File.basename(path) }.join(', ')}"
  end

  def local_files(device)
    problem = files_problem(device)
    problem ? abort(problem) : image_paths(device)
  end

  def localization(version, device)
    AppStore.in_locale(version.get_app_store_version_localizations, device.locale)
  end

  def screenshot_set(version, device)
    localization(version, device).get_app_screenshot_sets.find { |set| set.screenshot_display_type == device.display_type }
  end

  def registered(version, device)
    screenshot_set(version, device)&.app_screenshots || []
  end

  def announce(version, device, files)
    puts "バージョン #{version.version_string}（#{device.locale}）の#{device.label}の画像 " \
         "#{registered(version, device).size} 枚を消し、次の #{files.size} 枚に置き換えます。"
    files.each { |path| puts "  #{File.basename(path)}" }
  end

  def confirm!
    print '続けるには yes と入力: '
    abort('中止しました。') unless $stdin.gets.to_s.strip == 'yes'
  end

  def delete_all(version, device, timeout, interval)
    registered(version, device).each(&:delete!)

    deadline = Time.now + timeout
    until registered(version, device).empty?
      abort('削除がまだ反映されていません。少し待ってからやり直してください。') if Time.now > deadline
      sleep interval
    end
  end

  # fastlane は、画像の登録枠を作れないと、やり直しのたびに Apple のエラー文を標準出力に出す。
  def quietly_within(timeout)
    original = $stdout
    File.open(File::NULL, 'w') do |null_output|
      $stdout = null_output
      Timeout.timeout(timeout) { yield }
    ensure
      $stdout = original
    end
  end

  def upload(version, device, files, timeout)
    set = screenshot_set(version, device) ||
          localization(version, device).create_app_screenshot_set(attributes: { screenshotDisplayType: device.display_type })
    files.each do |path|
      quietly_within(timeout) { set.upload_screenshot(path: path, wait_for_processing: true) }
      puts "✓ #{File.basename(path)}"
    end
  end

  def replace(version, device, files, limits)
    puts "#{device.label}（#{device.locale}）"
    delete_all(version, device, limits.fetch(:timeout), limits.fetch(:interval))
    upload(version, device, files, limits.fetch(:upload_timeout))

    actual = registered(version, device).map(&:file_name).sort
    abort("登録された画像がリポジトリと違います: #{actual.join(', ')}") unless actual == files.map { |path| File.basename(path) }
  end

  def describe(devices)
    devices.empty? ? 'なし' : devices.map { |device| "#{device.label}（#{device.locale}）" }.join('、')
  end

  def replace_state(devices, index)
    "入れ替えが済んだもの: #{describe(devices.first(index))}\n" \
      "途中のもの: #{describe([devices[index]])}。画像が無いか、足りない場合があります。\n" \
      "まだ変えていないもの: #{describe(devices.drop(index + 1))}\n" \
      '原因を直してから、同じ操作をもう一度行えば、画像を入れ直せます。'
  end

  # fastlane は、画像の送信と Apple での処理の失敗を、RuntimeError で知らせる。
  def refusal_hint(error)
    return TOO_SLOW if error.is_a?(Timeout::Error)

    REFUSED if error.is_a?(Spaceship::UnexpectedResponse) || error.is_a?(RuntimeError)
  end

  def prepare(targets)
    StoreErrors.with_safe_errors(state: StoreErrors::NOTHING_CHANGED) do
      AppStore.connect!
      version = AppStore.editable_version(AppStore.find_app)
      # どれかの言語の欄が無いときも、消し始める前にここで止まる。
      targets.each { |device, files| announce(version, device, files) }
      version
    end
  end

  def run(devices, confirmed: false, timeout: DELETE_TIMEOUT_SECONDS, interval: POLL_INTERVAL_SECONDS,
          upload_timeout: UPLOAD_TIMEOUT_SECONDS)
    limits = { timeout: timeout, interval: interval, upload_timeout: upload_timeout }
    targets = devices.map { |device| [device, local_files(device)] }
    version = prepare(targets)
    confirm! unless confirmed

    targets.each_with_index do |(device, files), index|
      StoreErrors.with_safe_errors(state: replace_state(devices, index), refused: method(:refusal_hint)) do
        replace(version, device, files, limits)
      end
    end
    puts '完了しました。'
  end

  def main(arguments)
    devices, confirmed = parse(arguments)
    if devices.nil?
      abort("使い方: #{$PROGRAM_NAME} <all | #{DEVICES.keys.join('|')} #{AppStore::LOCALES.join('|')}> [#{CONFIRMED_OPTION}]")
    end
    run(devices, confirmed: confirmed)
  end
end

Screenshots.main(ARGV) if $PROGRAM_NAME == __FILE__
