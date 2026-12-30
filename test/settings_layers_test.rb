# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"
require_relative "support/written_settings"

class SettingsLayersTest < Minitest::Test
  Files = Data.define(:text) do
    def read(paths) = paths.to_h { [it, text] }
  end

  def test_takes_a_setting_that_a_file_has_once_from_the_first_layer_that_has_it = assert_equal(["major", "1.0.0"], layers(%(versions "major"\n), %(versions "patch"\noldest-version "1.0.0"\n)).then { [it.string("versions"), it.string("oldest-version")] })

  def test_has_nil_for_a_setting_that_no_layer_has = assert_equal([nil, nil], layers("", "\n").then { [it.string("name"), it.file("style-sheet")] })

  def test_adds_up_a_setting_that_a_file_can_repeat_the_first_layer_s_first = assert_equal %w[a b c], settings(%(exclude "a"\nexclude "b"\n), %(exclude "c"\n)).excluded.map(&:text)

  def test_applies_a_call_of_the_first_layer_before_one_of_the_next_wherever_each_is_in_its_file
    settings = settings(%(// A comment that puts the call after the other layer's.\ncall (regex)"cart" "basket"\n), %(call (regex)"basket" "bag"\n))

    assert_equal "Bag", settings.sidebar.sections.catch_all.naming.calls.folder(%w[cart])
  end

  def test_reads_a_file_from_the_files_of_the_layer_that_gives_it = assert_equal "of the set", layers("", %(version-index "list.erb"\n)).file("version-index").template.render({})

  private def settings(...) = RDoculous::Settings.of(layers(...))

  private def layers(own, shared) = RDoculous::SettingsLayers.new(all: { own => "of the gem", shared => "of the set" }.map { |text, files| WrittenSettings.layer(text, head: Files.new(files)) })
end
