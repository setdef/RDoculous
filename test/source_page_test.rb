# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SourcePageTest < Minitest::Test
  def test_has_its_file_s_name_without_its_extension_humanized_as_its_anchor_text = assert_equal ["App", "Cart Test", "Three Situations"], %w[test/app.rb test/cart_test.rb test/three_situations.rb].map { page(it).anchor_text(RDoculous::Calls::NONE) }

  def test_has_a_path_call_s_anchor_text_as_written_and_escaped = assert_equal "Cart &amp; checkout", page("test/cart_test.rb").anchor_text(calls(%(call "test/cart_test.rb" "Cart & checkout")))

  def test_has_its_file_s_name_rewritten_by_a_regex_call_before_it_is_humanized = assert_equal "Cart Spec", page("test/cart_test.rb").anchor_text(calls(%(call (regex)#"_test$"# "_spec")))

  def test_keeps_its_file_s_name_in_files_mode = assert_equal "cart_test.rb", RDoculous::Naming::Files.new(calls: RDoculous::Calls::NONE).page(page("test/cart_test.rb"))

  private def page(file) = RDoculous::SourcePage.new(path: file.sub(/\.rb\z/, "_rb.html"), title: "<code>#{File.basename(file)}</code>", file:)

  private def calls(text) = RDoculous::Calls.of(RDoculous::SettingsIn.new(document: Ferro::Kdl::KdlDocument.parse(text)).by_name.fetch("call"))
end
