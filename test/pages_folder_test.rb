# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class PagesFolderTest < Minitest::Test
  def test_leaves_the_folder_out_of_the_path_of_a_file_in_it = assert_equal %w[guide.md howto/pay.md], %w[doc/guide.md doc/howto/pay.md].map { folder.short(it) }

  def test_has_no_short_path_of_a_file_outside_it = assert_equal [nil] * 3, %w[README.md docs/guide.md lib/doc/guide.md].map { folder.short(it) }

  def test_gives_the_whole_path_of_a_name_in_it = assert_equal "doc/howto/pay.md", folder.whole("howto/pay.md")

  def test_reads_a_path_however_it_is_written = assert_equal %w[guide.md] * 2, ["doc/", "./doc"].map { folder(it).short("doc/guide.md") }

  def test_holds_no_file_at_the_root_or_outside_the_project = assert_equal [nil] * 3, [".", "../doc", "/doc"].map { folder(it).short("doc/guide.md") }

  def test_selects_the_markdown_and_rdoc_files_in_it = assert_equal %w[doc/guide.md doc/howto/pay.rdoc], %w[doc/guide.md doc/howto/pay.rdoc doc/logo.png README.md].select { folder.selects?(it) }

  private def folder(path = "doc") = RDoculous::PagesFolder.at(path)
end
