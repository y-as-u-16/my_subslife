require 'fileutils'
require 'minitest/autorun'
require 'stringio'
require 'tmpdir'

module AppStoreTestHelper
  # abort は標準エラーに理由を書いて SystemExit を投げる。
  def assert_aborts(pattern)
    _, message = capture_io { assert_raises(SystemExit) { yield } }
    assert_match(pattern, message)
  end

  def with_stubs(stubs, &block)
    return block.call if stubs.empty?

    (target, name, value), *rest = stubs
    original = target.method(name)
    target.define_singleton_method(name) { |*args, **options| value.respond_to?(:call) ? value.call(*args, **options) : value }
    begin
      with_stubs(rest, &block)
    ensure
      target.define_singleton_method(name, original)
    end
  end
end
