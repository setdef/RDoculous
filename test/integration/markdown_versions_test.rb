# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class MarkdownVersionsTest < Minitest::Test
  FILES = { "README.md" => "# The shop\n", "docs/guide.md" => "# The guide\n", "lib/shop.rb" => "# The shop.\nmodule Shop\nend\n" }.freeze

  OLD = { "docs/old.md" => "# Old\n" }.freeze

  UNRELEASED = "This page documents unreleased code."

  RELEASES = { "v1.0.0" => FILES.merge(OLD), "v1.1.0" => FILES }.freeze

  PRERELEASED = RELEASES.merge("v1.1.1.rc1" => FILES.merge(OLD)).freeze

  ALONE = /\A\[Shop v1\.1\.0 documentation\]\([^)]*index\.md\)\z/

  def setup = @public = File.join(@folder = Dir.mktmpdir("rdoculous-markdown-versions-test-"), "public")

  def teardown = FileUtils.rm_rf(@folder)

  def test_starts_each_page_of_an_older_release_with_a_way_to_the_latest = build.then do
    assert_equal(
      {
        "index.md" => "[Shop v1.0.0 documentation](index.md). The latest version is v1.1.0: read [this page for v1.1.0](../v1.1/index.md).",
        "Shop.md" => "[Shop v1.0.0 documentation](index.md). The latest version is v1.1.0: read [this page for v1.1.0](../v1.1/Shop.md).",
        "docs/guide_md.md" => "[Shop v1.0.0 documentation](../index.md). The latest version is v1.1.0: read [this page for v1.1.0](../../v1.1/docs/guide_md.md).",
        "docs/old_md.md" => "[Shop v1.0.0 documentation](../index.md). The latest version is v1.1.0, whose docs don't have this page: read [the list of their pages](../../v1.1/llms.txt).",
      },
      %w[index.md Shop.md docs/guide_md.md docs/old_md.md].to_h { [it, first_line("v1.0/#{it}")] }
    )
  end

  def test_starts_each_page_of_trunk_with_what_it_documents = build.then { assert_equal "[Shop trunk documentation](../index.md). #{UNRELEASED} The latest version is v1.1.0: read [this page for v1.1.0](../../v1.1/docs/guide_md.md).", first_line("trunk/docs/guide_md.md") }

  def test_says_on_every_page_of_an_older_release_that_it_isn_t_the_latest = build.then { assert_empty first_lines("v1.0").values.grep_v(/\A\[Shop v1\.0\.0 documentation\].* The latest version is v1\.1\.0[:,]/) }

  def test_starts_each_page_of_the_latest_release_with_its_version_alone = ["", "root latest\n", %(canonical-root "https://shop.example/"\n)].each do |settings|
    build(settings)
    folders = settings.start_with?("root") ? [""] : %w[v1.1 latest]
    lines = folders.flat_map { |folder| %w[index.md Shop.md docs/guide_md.md].map { first_line(File.join(*[folder, it].reject(&:empty?))) } }

    assert_empty lines.grep_v(ALONE), settings
    folders.reject(&:empty?).each { assert_empty first_lines(it).values.grep_v(ALONE), settings }
  end

  def test_says_that_trunk_is_unreleased_before_the_first_release = build(releases: {}).then { assert_empty %w[trunk latest].flat_map { first_lines(it).values }.grep_v(/\A\[Shop trunk documentation\]\([^)]*\)\. #{Regexp.escape(UNRELEASED)}\z/) }

  def test_leads_to_the_latest_folder_when_a_prerelease_has_the_folder_of_the_latest_release_s_series
    build(releases: PRERELEASED)

    assert_equal(
      {
        "v1.1/Shop.md" => "[Shop v1.1.1.rc1 documentation](index.md). The latest version is v1.1.0: read [this page for v1.1.0](../latest/Shop.md).",
        "v1.1/docs/old_md.md" => "[Shop v1.1.1.rc1 documentation](../index.md). The latest version is v1.1.0, whose docs don't have this page: read [the list of their pages](../../latest/llms.txt).",
        "v1.0/Shop.md" => "[Shop v1.0.0 documentation](index.md). The latest version is v1.1.0: read [this page for v1.1.0](../latest/Shop.md).",
        "latest/Shop.md" => "[Shop v1.1.0 documentation](index.md)",
      },
      %w[v1.1/Shop.md v1.1/docs/old_md.md v1.0/Shop.md latest/Shop.md].to_h { [it, first_line(it)] }
    )
  end

  def test_leads_to_a_file_of_the_project_s_at_a_page_s_markdown_path
    cart = FILES.merge("lib/shop.rb" => "# The shop.\nmodule Shop\n  # A cart.\n  class Cart\n  end\nend\n")
    taken = cart.merge("README.md" => "# The shop\n\n[It](Shop/Cart.md)\n", "Shop/Cart.md" => "The project's.\n", ".document" => "README.md lib\n")
    build(files: taken, releases: { "v1.0.0" => cart, "v1.1.0" => taken })

    assert_equal "The project's.\n", read("v1.1/Shop/Cart.md")
    assert_includes first_line("v1.0/Shop/Cart.md"), "[this page for v1.1.0](../../v1.1/Shop/Cart.md)"
  end

  def test_leads_every_first_line_to_files_that_the_build_wrote = ["", "root trunk\n", "root latest\n", "versions latest-and-trunk\n", "versions latest-and-trunk\nroot latest\n", %(canonical-root "https://shop.example/"\n)].product([RELEASES, PRERELEASED]).each do |settings, releases|
    build(settings, releases:)
    lines = Dir.glob("**/*.md", base: @public).to_h { [it, first_line(it)] }
    targets = lines.flat_map { |page, line| links(line).map { RDoculous::Url.new(text: it, page:).target } }

    refute_empty(lines.values.grep(/The latest version is v1\.1\.0/))
    assert_empty targets.reject { File.file?(File.join(@public, it)) }, settings
  end

  # Writes +releases+, the files of each release by its tag, the lowest first,
  # then +files+ on trunk.
  private def build(settings = "", files: FILES, releases: RELEASES)
    FileUtils.rm_rf(@public)
    repository = Repository.new
    releases.each do |tag, release|
      repository.git("rm", "-r", "--quiet", "--ignore-unmatch", ".")
      repository.write(release).commit(tag:)
    end
    repository.write(files.merge(RDoculous::SettingsFile::PATH => %(name "Shop"\n#{settings}))).commit
    RDoculous::Site.new(project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc")), output: RDoculous::OutputFolder.new(@public), console: RDoculous::NoConsole::NONE).build
  ensure
    repository&.delete
  end

  private def links(line) = Commonmarker.parse(line).walk.select { it.type == :link }.map(&:url)

  private def first_lines(folder) = Dir.glob("#{folder}/**/*.md", base: @public).to_h { [it, first_line(it)] }.tap { refute_empty it }

  private def first_line(file) = read(file).lines(chomp: true).first

  private def read(file) = File.read(File.join(@public, file))
end
