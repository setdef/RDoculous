# frozen_string_literal: true

require_relative "../test_helper"

# bin/setup compiles ferro-kdl and ferro-usage_lib, whose build loads libclang,
# and a stock Linux computer has none, so mise.toml installs one there.
class MiseTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  MISE = File.read(File.join(ROOT, "mise.toml"))
  SHA256 = /checksum = "sha256:\h{64}"/

  def test_mise_pins_no_tool_that_a_backend_installs_with_uv_or_pipx = refute_match(/^"(pypi|pipx):/, MISE)

  def test_mise_installs_libclang_on_linux_only = assert_match(/^\[tools\."http:libclang"\]\nversion = "[\d.]+"\nos = \["linux"\]$/, MISE)

  def test_each_linux_architecture_has_a_checked_libclang_wheel = %w[linux-x64 linux-arm64].each do |platform|
    assert_match(%r{^platforms\.#{platform} = \{ url = "https://files\.pythonhosted\.org/[^"]+\.whl", #{SHA256}, format = "zip" \}$}, MISE)
  end

  def test_clang_sys_is_pointed_at_the_wheel_only_where_it_is_installed
    env = File.read(File.join(ROOT, ".config/mise/libclang.env"))

    assert_match(/^LIBCLANG_PATH=\$\{RDOCULOUS_LIBCLANG\}$/, env)
    assert_includes MISE, 'tools["http:libclang"] is defined %}libclang{% else %}none{% endif %}.env'
  end
end
