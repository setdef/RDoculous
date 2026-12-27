# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/plain_rdoc"
require_relative "../support/rdoc_showcase"
require_relative "../support/repository"

# Someone who moves from rdoc keeps all that it gave them, and RDoculous adds to
# it. When this fails, RDoculous has changed or lost something of RDoc's. A
# difference that has to stay goes on the page for people who switch, with its
# reason, and only then does this test allow it.
class DriftTest < Minitest::Test
  # The section of the sidebar that lists the pages is RDoculous's.
  PAGES = %r{<div id="fileindex-section" class="nav-section">.*?</details>\s*</div>}m

  # One version at the root gives the docs RDoc's addresses.
  SETTINGS = <<~KDL
    name "Shop"
    root "trunk"
    versions "trunk"
    check-links #false
  KDL

  ARGUMENTS = ["--main", "README.rdoc", "--title", "Shop trunk"].freeze

  # RDoculous renders a .md file as GitHub does.
  MARKDOWN = "_md.html"

  def setup
    @repository = Repository.new.write(RDoculous::SettingsFile::PATH => SETTINGS)
    @rdoc = Dir.mktmpdir("rdoculous-drift-test-")
  end

  def teardown = [@repository.root, @rdoc].each { FileUtils.rm_rf(it) }

  def test_a_site_has_all_that_rdoc_writes = assert_no_drift(RDocShowcase::FILES)

  def test_a_site_has_all_that_rdoc_writes_with_its_options = assert_no_drift({ **RDocShowcase::FILES, ".rdoc_options" => RDocShowcase::OPTIONS })

  def test_a_site_has_all_that_rdoc_writes_of_a_project_without_code = assert_no_drift(RDocShowcase::WITHOUT_CODE)

  private def assert_no_drift(project)
    write(project)
    pages, others = (files(@rdoc) - ["created.rid"]).partition { it.end_with?(".html") }

    assert_empty files(@rdoc) - files(site), "The site lacks files that rdoc writes"
    others.each { assert_equal read(@rdoc, it), read(site, it), it }
    pages.reject { it.end_with?(MARKDOWN) }.each { assert_same_page(it) }
  end

  private def assert_same_page(page)
    theirs, ours = [@rdoc, site].map { read(it, page) }

    assert_empty links(theirs[PAGES]) - links(ours[PAGES]), "#{page} lists fewer pages than RDoc's"
    assert_in_order(*[theirs, ours].map { tokens(it.sub(PAGES, "<pages>")) }, page)
  end

  # Whether +ours+ has each of +theirs+, in their order, whatever is between them.
  private def assert_in_order(theirs, ours, page)
    rest = ours.each
    theirs.each_with_index do |token, index|
      nil until rest.next == token
    rescue StopIteration
      flunk "#{page} lacks RDoc's #{token} after #{theirs[[index - 5, 0].max, 5].join}"
    end
  end

  private def write(project)
    @repository.write(project).commit
    PlainRDoc.write(@repository.root, @rdoc, "--force-output", *ARGUMENTS)

    assert_equal 0, RDoculous::CommandLine.new(out: StringIO.new, err: StringIO.new, folder: @repository.root).run(["build"])
  end

  private def site = File.join(@repository.root, "tmp/site")

  private def files(folder) = Dir.glob("**/*", base: folder).select { File.file?(File.join(folder, it)) }

  private def read(folder, file) = File.read(File.join(folder, file), encoding: "UTF-8")

  private def links(html) = html.to_s.scan(/<a href="([^"]*)"/).flatten

  private def tokens(html) = html.gsub(/\s+/, " ").scan(/<[^>]+>|[^<]+/).map(&:strip).reject(&:empty?)
end
