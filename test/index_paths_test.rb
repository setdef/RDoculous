# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class IndexPathsTest < Minitest::Test
  PATHS = RDoculous::IndexPaths.new(Set["docs.html", "docs/index.html", "api/v1_0/index.html", "été/index.html"])

  def test_is_where_a_server_looks_for_a_folder_s_page = assert_equal "guides/index.html", PATHS.of("guides")

  def test_is_beside_the_pages_that_rdoc_writes_of_the_folder_s_files = assert_equal "guides/v1_0/index.html", PATHS.of("guides/v1.0")

  def test_has_another_name_when_a_page_of_rdoc_s_has_the_path_on_a_disk_that_ignores_case = assert_equal %w[docs/index.folder.html Docs/index.folder.html api/v1_0/index.folder.html ÉTÉ/index.folder.html], %w[docs Docs api/v1.0 ÉTÉ].map { PATHS.of(it) }

  def test_has_a_name_that_rdoc_gives_to_no_page = assert_equal "docs/index_folder.html", RDoc::TopLevel.new("docs/index.folder").http_url

  def test_tells_where_the_index_is_that_a_link_to_its_folder_doesn_t_find = assert_equal ["docs/index.folder.html", nil], %w[docs guides].map { PATHS.moved(it) }
end
