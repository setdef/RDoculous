# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../../tasks/mac_gems/mac_gems"

class MacGemsTest < Minitest::Test
  MISE = File.read(File.expand_path("../../mise.toml", __dir__))
  Spec = Data.define(:name, :version, :extensions, :source, :runtime_dependencies)
  Source = Data.define(:options)
  Dependency = Data.define(:name)
  RUST = { extensions: %w[ext/extconf.rb], dependencies: %w[rb_sys] }.freeze
  LOCKED = {
    "zeitwerk" => { version: "2.8.3" },
    "selma" => { version: "0.5.4", **RUST },
    "ferro-kdl" => { version: "0.6.0", revision: "a" * 40, **RUST },
    "rb_sys" => { version: "0.9.130", dependencies: %w[rake-compiler-dock] },
    "rake-compiler-dock" => { version: "1.12.0" },
  }.freeze

  def test_the_name_stays_when_a_gem_without_an_extension_moves = assert_equal artifact(app), artifact(app("zeitwerk" => { version: "2.9.0" }))

  def test_the_name_changes_with_each_thing_that_fledge_compiles_a_gem_again_for
    moves = [{ "selma" => { version: "0.5.5" } }, { "ferro-kdl" => { revision: "b" * 40 } }, { "rb_sys" => { version: "0.9.131" } }, { "rake-compiler-dock" => { version: "1.12.1" } }]
    names = moves.map { artifact(app(it)) } << artifact(app, MISE.sub(/(?<=^version = ")[\d.]+(?="\nos = \["linux", "macos)/, "9.9.9"))

    assert_equal 5, (names - [artifact(app)]).uniq.size
  end

  def test_the_name_doesn_t_depend_on_the_order_of_the_gems = assert_equal artifact(app), artifact(app.reverse)

  def test_the_name_doesn_t_depend_on_the_fledge_of_windows = assert_equal artifact(app), artifact(app, MISE.sub(/(?<=^version = ")[\d.]+(?="\nos = \["windows"\]\nstrip)/, "9.9.9"))

  def test_stops_when_mise_toml_has_no_fledge_for_macos = assert_raises(KeyError) { artifact(app, "[tools]\n") }

  def test_the_app_s_gems_have_a_name = assert_match(/\Amac-gems-\h{16}\z/, MacGems.of_app)

  private def artifact(specs, mise = MISE) = MacGems.artifact(specs, mise)

  private def app(moves = {}) = LOCKED.map { |name, locked| spec(name, **locked, **moves.fetch(name, {})) }

  private def spec(name, version:, revision: nil, extensions: [], dependencies: []) = Spec.new(name:, version:, extensions:, source: Source.new({ "revision" => revision }), runtime_dependencies: dependencies.map { Dependency.new(it) })
end
