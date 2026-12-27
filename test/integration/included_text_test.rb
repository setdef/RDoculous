# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class IncludedTextTest < Minitest::Test
  FILES = {
    "README.rdoc" => "= Shop\n\n:include: MIT-LICENSE\n",
    "doc/guide.rdoc" => "= Guide\n\n:include: ../examples/order.txt\n",
    "lib/shop.rb" => "# The shop.\n#\n# :include: hours.txt\n#\n# :include: precios-del-té.txt\nmodule Shop\nend\n",
    "MIT-LICENSE" => "Copy the shop.\n",
    "examples/order.txt" => "Order a tea.\n",
    "lib/hours.txt" => "Open at nine.\n",
    "precios-del-té.txt" => "Two euros.\n",
  }.freeze

  TEXTS = { "README_rdoc.html" => "Copy the shop.", "doc/guide_rdoc.html" => "Order a tea.", "Shop.html" => "Open at nine.|Two euros." }.freeze

  def setup = @repository = Repository.new

  def teardown = @repository.delete

  def test_puts_the_text_of_a_file_without_a_page_where_a_page_or_a_comment_includes_it = assert_equal TEXTS, texts(built(FILES))

  def test_copies_no_file_to_the_site_for_the_text_that_a_page_includes = built(FILES).then { |site| assert_empty(FILES.keys.last(4).select { File.exist?(File.join(site, it)) }) }

  def test_puts_the_text_of_a_file_in_a_folder_that_rdoc_s_options_give_where_a_page_includes_it
    files = { ".rdoc_options" => "rdoc_include:\n- examples\n", "README.rdoc" => "= Shop\n\n:include: order.txt\n", "examples/order.txt" => "Order a tea.\n" }

    assert_includes readme(built(files)), "<p>Order a tea.</p>"
  end

  # As with rdoc's --exclude, which keeps a file from having a page and leaves
  # its text where a page includes it.
  def test_puts_the_text_of_an_excluded_file_where_a_page_includes_it = assert_equal TEXTS, texts(built(FILES.merge(RDoculous::SettingsFile::PATH => %(exclude "examples" "lib/hours.txt" "MIT-LICENSE"\n))))

  def test_puts_the_text_of_a_file_that_rdoc_isn_t_to_read_where_a_page_includes_it_outside_a_repository = assert_equal TEXTS, texts(built_outside_a_repository(FILES.merge(".document" => "README.rdoc\ndoc/guide.rdoc\nlib/shop.rb\n")))

  HIDDEN = { "README.rdoc" => "= Shop\n\n:include: .github/order.txt\n", ".github/order.txt" => "Order a tea.\n" }.freeze

  def test_puts_the_text_of_a_hidden_file_where_a_page_includes_it = assert_includes readme(built(HIDDEN)), "<p>Order a tea.</p>"

  def test_puts_the_text_of_a_hidden_file_where_a_page_includes_it_outside_a_repository = assert_includes readme(built_outside_a_repository(HIDDEN)), "<p>Order a tea.</p>"

  private def built(files)
    @repository.write(files).commit
    site
  end

  private def built_outside_a_repository(files)
    FileUtils.rm_rf(File.join(@repository.root, ".git"))
    @repository.write(files)
    site
  end

  private def site
    assert_equal 0, RDoculous::CommandLine.new(out: StringIO.new, err: StringIO.new, folder: @repository.root).run(%w[build])
    File.join(@repository.root, "tmp/site/trunk")
  end

  private def readme(site) = File.read(File.join(site, "README_rdoc.html"))

  private def texts(site) = TEXTS.to_h { |page, text| [page, File.read(File.join(site, page)).scan(%r{(?<=<p>)(?:#{text})(?=</p>)}).join("|")] }
end
