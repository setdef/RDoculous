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

# On musl, the gate runs on the Ruby of the Fledge runtime that the app ships
# with, which mise.musl.toml installs from the release of the Fledge that
# build/Gemfile.lock locks.
class MiseMuslTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  MUSL = File.read(File.join(ROOT, "mise.musl.toml"))
  FLEDGE = File.read(File.join(ROOT, "build/Gemfile.lock"))[/^    fledge \(([\d.]+)\)$/, 1]

  def test_mise_installs_neither_its_ruby_nor_the_glibc_libclang = assert_match(/^disable_tools = \["ruby", "http:libclang"\]$/, MUSL)

  def test_the_runtime_is_that_of_the_locked_fledge = assert_match(/^\[tools\."http:fledge-runtime"\]\nversion = "#{FLEDGE}"$/, MUSL)

  def test_each_musl_architecture_has_a_checked_runtime_of_the_locked_fledge = { "linux-x64" => "x86_64", "linux-arm64" => "aarch64" }.each do |key, cpu|
    url = "https://github.com/setdef/Fledge/releases/download/v#{FLEDGE}/fledge-runtime-#{FLEDGE}-#{cpu}-linux-musl.tar.gz"

    assert_match(/^platforms\.#{key} = \{ url = "#{Regexp.escape(url)}", #{MiseTest::SHA256} \}$/, MUSL)
  end
end
