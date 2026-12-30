# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/plain_rdoc"
require_relative "../support/rdoc_showcase"
require_relative "../support/repository"
require_relative "../support/text_colors"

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

    assert_empty pages(theirs) - links(ours[PAGES]), "#{page} lists fewer pages than RDoc's"
    assert_in_order(*[theirs, ours].map { tokens(it.sub(PAGES, "<pages>")) }, page)
  end

  # RDoc lists a page by its path, without the escapes that a URL needs.
  private def pages(html) = links(html[PAGES]).map { RDoculous::PercentEscapes.write(it) }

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

    status = nil
    # RDoc warns of the examples in its references that lead nowhere.
    capture_io { status = RDoculous::CommandLine.new(out: StringIO.new, err: StringIO.new, folder: @repository.root).run(["build"]) }

    assert_equal 0, status
  end

  private def site = File.join(@repository.root, "tmp/site")

  private def files(folder) = Dir.glob("**/*", base: folder).select { File.file?(File.join(folder, it)) }

  private def read(folder, file) = File.read(File.join(folder, file), encoding: "UTF-8")

  private def links(html) = html.to_s.scan(/<a href="([^"]*)"/).flatten

  private def tokens(html) = html.gsub(/\s+/, " ").scan(/<[^>]+>|[^<]+/).map(&:strip).reject(&:empty?)
end

# DriftTest compares pages, and can't see what a style sheet or a script does to
# them. The default theme's touch only what RDoculous adds, but for its repairs.
class DriftOfTheDefaultThemeTest < Minitest::Test
  # In a selector, what only RDoculous's pages have, or a Markdown file's.
  ADDED = /rdoculous|\.markdown-alert|\.footnote|\.hl-|\.anchor\b|aria-current|\.task-list-item/

  # A reader couldn't read a long name under the search box, an image or a video
  # wider than the page, or code under its copy button.
  REPAIRED = ["header.top-navbar .navbar-brand", "main img", "main video", ".code-block-wrapper", "main .code-block-wrapper > pre"].freeze

  # The math and diagrams of a Markdown file, with the box that RDoc's script puts
  # around each block, then what is looked up inside a diagram and the actions.
  LOOKED_UP = ["[data-math-style]", 'pre[lang="mermaid" i]', ".code-block-wrapper", "svg", "a[type]", '[role="status"]', "span", "path"].freeze

  # Aliki also stores a scheme that nobody chose, so only a press of its button
  # says that a reader chose one, which counts on every site at a host
  # (docs/explanation/moving-from-rdoc.md).
  SCHEME_BUTTON = "theme-toggle"

  ALIKI_HEADER = File.join(Gem.loaded_specs.fetch("rdoc").full_gem_path, "lib/rdoc/generator/template/aliki/_header.rhtml")

  def test_its_style_sheet_styles_rdoc_s_part_only_to_repair_it = assert_equal REPAIRED, styles.flat_map(&:selectors).grep_v(ADDED).uniq

  def test_its_script_looks_up_nothing_of_rdoc_s_but_the_color_scheme_button = assert_empty script.scan(/(?:querySelector(?:All)?|closest)\('([^']+)'\)/).flatten.grep_v(ADDED) - LOOKED_UP - ["##{SCHEME_BUTTON}"]

  # After a move of RDoc that renames it, the script would do nothing, without a word.
  def test_rdoc_has_the_color_scheme_button_that_its_script_looks_up
    assert_includes script, "getElementById('#{SCHEME_BUTTON}')"
    assert_includes File.read(ALIKI_HEADER), %(<button id="#{SCHEME_BUTTON}")
  end

  # A color of an alert's that only gets a name doesn't show.
  private def styles = TextColors::StyleSheet.read(RDoculous::Theme::STYLESHEET).rules.reject { |rule| rule.declarations.keys.all? { it.start_with?("--rdoculous") } }

  private def script = File.read(RDoculous::Theme::SCRIPT)
end
