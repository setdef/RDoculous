# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"

class MiseTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)
  MISE = File.read(File.join(ROOT, "mise.toml"))
  SHA256 = /checksum = "sha256:\h{64}"/
  WHEEL = %r{\{ url = "https://files\.pythonhosted\.org/[^"]+\.whl", #{SHA256}, format = "zip" \}}

  def test_mise_pins_no_tool_that_a_backend_installs_with_uv_or_pipx = refute_match(/^"(pypi|pipx):/, MISE)

  def test_mise_installs_libclang_s_wheel_on_linux_and_x64_windows = assert_match(%r{^\[tools\."http:libclang"\]\nversion = "[\d.]+"\nos = \["linux", "windows/x64"\]$}, MISE)

  def test_each_platform_of_libclang_has_a_checked_wheel = %w[linux-x64 linux-arm64 windows-x64].each do |platform|
    assert_match(/^platforms\.#{platform} = #{WHEEL}$/, MISE)
  end

  def test_mise_installs_clang_s_headers_on_x64_windows_only = assert_match(%r{^\[tools\."http:ziglang"\]\nversion = "[\d.]+"\nos = \["windows/x64"\]\nplatforms\.windows-x64 = #{WHEEL}$}, MISE)

  def test_mise_installs_msys2_s_compiler_on_windows_only
    ucrt64, clangarm64 = %w[ucrt64 clangarm64].map { %r{\{ url = "https://github\.com/ruby/setup-msys2-gcc/releases/download/v[\d.]+/msys2-#{it}\.7z", #{SHA256} \}} }

    assert_match(/^\[tools\."http:msys2"\]\nversion = "[\d.]+"\nos = \["windows"\]\nplatforms\.windows-x64 = #{ucrt64}\nplatforms\.windows-arm64 = #{clangarm64}$/, MISE)
  end

  def test_arm64_windows_reads_ruby_s_headers_with_msys2_s_libclang = assert_includes MISE, '{% elif tools["http:msys2"] is defined %}{{ tools["http:msys2"].path }}/clangarm64/bin{% endif %}'

  OUTFIT_RUBY = %r{\{ url = "https://github\.com/outfit-rb/builds/releases/download/(v[\d.]+)/ruby-[^"]+\.(\w+)\.tar\.gz", #{SHA256} \}$}

  def test_each_platform_has_a_checked_ruby_of_outfit = { "macos-arm64" => "macos", "linux-x64" => "x86_64_linux", "linux-arm64" => "arm64_linux", "windows-x64" => "x86_64_windows", "windows-arm64" => "arm64_windows" }.each do |platform, build|
    assert_equal build, MISE[/^platforms\.#{platform} = #{OUTFIT_RUBY}/, 2]
  end

  def test_every_platform_has_the_ruby_of_one_release_of_outfit = assert_equal 1, MISE.scan(/^platforms\.\S+ = #{OUTFIT_RUBY}/).map(&:first).uniq.size

  # mise skips a version it has installed, whatever URL the pin has now, and
  # two releases of Outfit can give a Ruby of one version.
  def test_mise_installs_the_ruby_under_its_release_of_outfit
    version = MISE[/^\[tools\."http:ruby"\]\nversion = "([^"]+)"$/, 1]

    assert_equal "v#{version}", MISE[/^platforms\.linux-x64 = #{OUTFIT_RUBY}/, 1]
  end

  ALIBI = MISE[%r{^\[tools\."github:setdef/Alibi"\]\n.*?(?=\n\n)}m].to_s

  def test_mise_installs_one_exact_version_of_alibi = assert_match(/^version = "\d+\.\d+\.\d+"$/, ALIBI)

  def test_mise_puts_alibi_on_path_without_the_ruby_inside_it = assert_includes ALIBI, %(strip_components = 1\nbin_path = ".")

  def test_each_platform_of_alibi_has_a_checked_archive = { "macos-arm64" => "arm64-darwin.tar.gz", "linux-x64" => "x86_64-linux.tar.gz", "linux-arm64" => "aarch64-linux.tar.gz", "windows-x64" => "x64-mingw-ucrt.zip" }.each do |platform, archive|
    assert_match(/^platforms\.#{platform} = \{ asset_pattern = "alibi-#{Regexp.escape(archive)}", #{SHA256} \}$/, ALIBI)
  end

  def test_arm64_windows_runs_alibi_s_x64_build = assert_match(/^platforms\.windows-arm64 = \{ asset_pattern = "alibi-x64-mingw-ucrt\.zip", #{SHA256} \}$/, ALIBI)

  CUTTER = MISE[%r{^\[tools\."github:setdef/Cutter"\]\n.*?(?=\n\n)}m].to_s

  def test_each_platform_of_cutter_has_a_checked_archive = { "macos-arm64" => "arm64-darwin.tar.gz", "linux-x64" => "x86_64-linux.tar.gz", "linux-arm64" => "aarch64-linux.tar.gz", "windows-x64" => "x64-mingw-ucrt.zip", "windows-arm64" => "x64-mingw-ucrt.zip" }.each do |platform, archive|
    assert_match(/^platforms\.#{platform} = \{ asset_pattern = "cutter-#{Regexp.escape(archive)}", #{SHA256} \}$/, CUTTER)
  end

  FLEDGE = MISE[%r{^\[tools\."github:setdef/Fledge"\]\n.*?(?=\n\n)}m].to_s

  def test_every_system_installs_one_exact_version_of_fledge = assert_match(%r{^version = "\d+\.\d+\.\d+"\nos = \["linux", "macos/arm64", "windows"\]$}, FLEDGE)

  def test_mise_puts_fledge_on_path_without_the_ruby_inside_it = assert_includes FLEDGE, %(strip_components = 1\nbin_path = ".")

  def test_each_platform_of_fledge_has_a_checked_archive = { "macos-arm64" => "arm64-darwin.tar.gz", "linux-x64" => "x86_64-linux.tar.gz", "linux-arm64" => "aarch64-linux.tar.gz", "windows-x64" => "x64-mingw-ucrt.zip", "windows-arm64" => "aarch64-mingw-ucrt.zip" }.each do |platform, archive|
    assert_match(/^platforms\.#{platform} = \{ asset_pattern = "fledge-#{Regexp.escape(archive)}", #{SHA256} \}$/, FLEDGE)
  end

  def test_mise_tells_rake_the_release_of_poka_yoke_mutation_it_installs = assert_includes MISE, %(RDOCULOUS_PYM_VERSION = { value = '{% if tools["http:pym"] is defined %}{{ tools["http:pym"].version }}{% endif %}', tools = true })

  def test_mise_installs_no_other_ruby = refute_match(/^ruby = /, MISE)

  def test_windows_compiles_with_a_mingw_toolchain_of_the_same_rust
    rust = MISE[/^rust = \[\n.*?^\]$/m]
    version = rust[/\{ version = "([\d.]+)", os = \["unix"\] \}/, 1]

    assert_includes rust, %({ version = "#{version}-x86_64-pc-windows-gnu", os = ["windows/x64"] })
    assert_includes rust, %({ version = "#{version}-aarch64-pc-windows-gnullvm", os = ["windows/arm64"] })
  end

  def test_clang_reads_ruby_s_headers_on_windows_as_mingw_s = assert_includes MISE, '{% if tools["http:ziglang"] is defined %}--target=x86_64-pc-windows-gnu '

  def test_fledge_is_pointed_at_mise_s_msys2_only_where_it_is_installed
    env = File.read(File.join(ROOT, ".config/mise/msys2.env"))

    assert_match(/^MSYS2_PATH=\$\{RDOCULOUS_MSYS2\}$/, env)
    assert_includes MISE, 'tools["http:msys2"] is defined %}msys2{% else %}none{% endif %}.env'
  end

  def test_clang_sys_is_pointed_at_a_libclang_only_where_one_is_installed
    env = File.read(File.join(ROOT, ".config/mise/libclang.env"))

    assert_match(/^LIBCLANG_PATH=\$\{RDOCULOUS_LIBCLANG\}$/, env)
    assert_includes MISE, 'tools["http:libclang"] is defined or tools["http:msys2"] is defined %}libclang{% else %}none{% endif %}.env'
  end
end
