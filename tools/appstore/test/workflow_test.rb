require 'open3'
require 'yaml'
require_relative 'test_helper'

# Store Listing のワークフローを、選んだ操作だけが動くか、鍵の扱いが変わっていないかの面から確かめる。
class WorkflowTest < Minitest::Test
  WORKFLOW = YAML.load_file(File.expand_path('../../../.github/workflows/store-listing.yml', __dir__)).freeze
  STEP = WORKFLOW.dig('jobs', 'register', 'steps').last.freeze
  # 値をそのまま渡していることと、シェルに解釈されないことを確かめるための入力。
  INPUTS = { 'VERSION' => '1.3.0 $(id)', 'BUILD' => '20; id', 'SUBMISSION' => '1.3.0 (20)' }.freeze
  COMMANDS = {
    '確認だけ' => %w[store_status.rb],
    'バージョンを作る' => ['create_version.rb', '1.3.0 $(id)'],
    '掲載文' => %w[sync_text.rb],
    '画像' => %w[sync_screenshots.rb all --yes],
    'ビルドの差し替え' => ['select_build.rb', '20; id'],
    '審査に提出' => ['submit_for_review.rb', '--submit-selected', '1.3.0 (20)']
  }.freeze

  # bundle を偽物に替え、呼ばれたコマンドと引数だけを書き出す。
  def run_step(content, attempt: '1')
    script = "bundle() { printf '%s\\n' \"$@\"; }\n#{STEP.fetch('run')}"
    output, status = Open3.capture2(INPUTS.merge('CONTENT' => content, 'RUN_ATTEMPT' => attempt), 'bash', '-e', '-c', script)
    [output.force_encoding('UTF-8'), status.success?]
  end

  def expected_output(content)
    script, *arguments = COMMANDS.fetch(content)
    ['exec', 'ruby', "tools/appstore/#{script}", *arguments].map { |word| "#{word}\n" }.join
  end

  def test_runs_only_the_chosen_operation
    options = WORKFLOW.fetch(true).dig('workflow_dispatch', 'inputs', 'content', 'options')
    assert_equal COMMANDS.keys, options
    options.each { |content| assert_equal [expected_output(content), true], run_step(content) }
  end

  def test_runs_nothing_for_an_unknown_operation
    output, success = run_step('その他')
    refute success
    refute_match(/appstore/, output)
  end

  def test_refuses_to_repeat_a_submission_or_a_replacement
    %w[ビルドの差し替え 審査に提出].each do |content|
      output, success = run_step(content, attempt: '2')
      refute success
      assert_match(/Re-run できません。この Re-run では何も変えていません/, output)
      refute_match(/appstore/, output)
    end
    assert_equal [expected_output('掲載文'), true], run_step('掲載文', attempt: '2')
    assert_equal '${{ github.run_attempt }}', STEP.dig('env', 'RUN_ATTEMPT')
  end

  def test_passes_optional_inputs_through_the_environment
    inputs = WORKFLOW.fetch(true).dig('workflow_dispatch', 'inputs')
    INPUTS.each_key do |name|
      refute inputs.dig(name.downcase, 'required')
      assert_equal "${{ inputs.#{name.downcase} }}", STEP.dig('env', name)
    end
    refute_includes STEP.fetch('run'), '${{'
  end

  def test_runs_one_at_a_time_without_cancelling
    assert_equal({ 'group' => 'store-listing', 'cancel-in-progress' => false }, WORKFLOW.fetch('concurrency'))
  end

  def test_gives_the_keys_only_to_the_last_step
    names = %w[APP_STORE_CONNECT_KEY_ID APP_STORE_CONNECT_ISSUER_ID APP_STORE_CONNECT_API_KEY DEVELOPMENT_TEAM]
    names.each { |name| assert_equal "${{ secrets.#{name} }}", STEP.dig('env', name) }
    assert_equal names.size, YAML.dump(WORKFLOW).scan('secrets.').size
  end
end
