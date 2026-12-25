# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class ActionsTest < Minitest::Test
  def test_offers_to_copy_a_page_s_markdown_file_then_to_view_it = assert_match(
    %r{\A<div class="rdoculous-actions rdoculous-actions-first">\n.*<button type="button">.*<span>Copy as Markdown</span></button>\n<a href="guide_md\.md" type="text/markdown">.*<span>View as Markdown</span></a>\n<span role="status"></span>\n</div>\n\z}m,
    RDoculous::Theme::Actions.on("guide_md.md").at("first")
  )

  def test_offers_nothing_on_a_page_without_a_markdown_file = assert_equal "", RDoculous::Theme::Actions.on(nil).at("first")

  def test_hides_the_button_from_a_reader_without_scripts = assert_includes RDoculous::Theme::Actions.on("guide_md.md").at("first"), "<noscript><style>.rdoculous-actions button { display: none !important; }</style></noscript>\n<button"
end
