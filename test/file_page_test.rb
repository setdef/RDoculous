# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class FilePageTest < Minitest::Test
  Rendered = Data.define(:path, :http_url)

  def test_locates_a_page_at_its_path = assert_equal "doc/guide_md.html", RDoculous::FilePage.located(Rendered.new(path: "doc/guide_md.html", http_url: "doc/guide_md.html"))

  def test_locates_the_main_page_at_its_file_s_own_page = assert_equal "README_md.html", RDoculous::FilePage.located(Rendered.new(path: "index.html", http_url: "README_md.html"))
end
