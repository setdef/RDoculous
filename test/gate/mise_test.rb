# frozen_string_literal: true

require_relative "../test_helper"

# bin/setup compiles the gems written in Rust, whose build loads libclang, and a
# stock Linux or Windows computer has none, so mise.toml installs one there. A
# stock Windows computer has no C compiler or make either, for the gems written
# in C, so mise.toml installs MSYS2's there.
class MiseTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  MISE = File.read(File.join(ROOT, "mise.toml"))
  SHA256 = /checksum = "sha256:\h{64}"/
  WHEEL = %r{\{ url = "https://files\.pythonhosted\.org/[^"]+\.whl", #{SHA256}, format = "zip" \}}

  def test_mise_pins_no_tool_that_a_backend_installs_with_uv_or_pipx = refute_match(/^"(pypi|pipx):/, MISE)

  def test_mise_installs_libclang_on_linux_and_windows = assert_match(/^\[tools\."http:libclang"\]\nversion = "[\d.]+"\nos = \["linux", "windows"\]$/, MISE)

  def test_each_platform_of_libclang_has_a_checked_wheel = %w[linux-x64 linux-arm64 windows-x64].each do |platform|
    assert_match(/^platforms\.#{platform} = #{WHEEL}$/, MISE)
  end

  def test_mise_installs_clang_s_headers_on_windows_only = assert_match(/^\[tools\."http:ziglang"\]\nversion = "[\d.]+"\nos = \["windows"\]\nplatforms\.windows-x64 = #{WHEEL}$/, MISE)

  def test_mise_installs_msys2_s_compiler_on_windows_only
    archive = %r{\{ url = "https://github\.com/ruby/setup-msys2-gcc/releases/download/v[\d.]+/msys2-ucrt64\.7z", #{SHA256} \}}

    assert_match(/^\[tools\."http:msys2"\]\nversion = "[\d.]+"\nos = \["windows"\]\nplatforms\.windows-x64 = #{archive}$/, MISE)
  end

  def test_windows_compiles_with_the_gnu_toolchain_of_the_same_rust
    rust = MISE[/^rust = \[\n.*?^\]$/m]
    version = rust[/\{ version = "([\d.]+)", os = \["unix"\] \}/, 1]

    assert_includes rust, %({ version = "#{version}-x86_64-pc-windows-gnu", os = ["windows"] })
  end

  def test_clang_reads_ruby_s_headers_on_windows_as_mingw_s = assert_includes MISE, '{% if tools["http:ziglang"] is defined %}--target=x86_64-pc-windows-gnu '

  def test_fledge_is_pointed_at_mise_s_msys2_only_where_it_is_installed
    env = File.read(File.join(ROOT, ".config/mise/msys2.env"))

    assert_match(/^MSYS2_PATH=\$\{RDOCULOUS_MSYS2\}$/, env)
    assert_includes MISE, 'tools["http:msys2"] is defined %}msys2{% else %}none{% endif %}.env'
  end

  def test_clang_sys_is_pointed_at_the_wheel_only_where_it_is_installed
    env = File.read(File.join(ROOT, ".config/mise/libclang.env"))

    assert_match(/^LIBCLANG_PATH=\$\{RDOCULOUS_LIBCLANG\}$/, env)
    assert_includes MISE, 'tools["http:libclang"] is defined %}libclang{% else %}none{% endif %}.env'
  end
end
