# App Store Connect での失敗を、Apple のエラー文を出さずに伝える。
#
# エラー文には Team ID などが入ることがあり、GitHub Actions の実行の記録は公開されるため。
require 'spaceship'

module StoreErrors
  CHECK_FIRST = 'やり直す前に「確認だけ」で状態を確かめてください。'.freeze
  NOTHING_CHANGED = '何も変えていません。原因を直してから、もう一度行ってください。'.freeze
  NETWORK_ERRORS = [Faraday::ConnectionFailed, Faraday::TimeoutError, Faraday::SSLError].freeze

  module_function

  # fastlane は、掲載文と画像の失敗を別の例外で包むため、そのままでは原因を見分けられない。
  def original(error)
    error.is_a?(Spaceship::AppStoreLocaleError) && error.cause ? error.cause : error
  end

  # refused は書き込むときだけ渡す。断られた例外を受け取り、確かめるところの文を返す。
  def failure_reason(error, refused: nil)
    case error
    when Spaceship::UnauthorizedAccessError
      '鍵が受け付けられませんでした。キー ID・Issuer ID・秘密鍵の組み合わせと、鍵が無効になっていないかを確かめてください。'
    when Spaceship::ProgramLicenseAgreementUpdated
      'Apple との契約に、同意が要るものがあります。App Store Connect の画面で確かめてください。'
    when Spaceship::AccessForbiddenError
      "鍵に、#{refused ? '書き込む' : '読み取る'}権限がありません。App Store Connect の画面で、鍵の役割と Apple Developer の契約を確かめてください。"
    when *NETWORK_ERRORS
      "App Store Connect と通信できませんでした（#{error.class}）。時間をおいてやり直してください。"
    else
      other_reason(error, refused)
    end
  end

  def other_reason(error, refused)
    return "App Store Connect から読み取れませんでした（#{error.class}）。時間をおいてやり直してください。" if refused.nil?

    hint = safe_hint(error, refused)
    "App Store Connect に登録できませんでした（#{error.class}）。#{hint || '時間をおいてやり直してください。'}"
  end

  # ここで例外が出ると、Ruby が元の Apple のエラー文まで表示する。
  def safe_hint(error, refused)
    refused.call(error)
  rescue StandardError
    nil
  end

  # state には、失敗したときにどこまで変わっているかと、やり直し方を渡す。
  def with_safe_errors(state: nil, refused: nil)
    yield
  rescue SystemExit
    warn(state) if state
    raise
  rescue SignalException
    # 捕まえないと、Ruby が、待っていたあいだの Apple のエラー文まで表示する。
    abort(['途中で止められました。', state].compact.join("\n"))
  rescue Exception => e
    # StandardError だけでは、素通りした例外の文が公開される。
    abort([failure_reason(original(e), refused: refused), state].compact.join("\n"))
  end
end
