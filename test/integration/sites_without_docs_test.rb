# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

require "stringio"

class SitesWithoutDocsTest < Minitest::Test
  SETTINGS = ".config/rdoculous/config.kdl"

  NOTICE = "There are no docs yet."

  def setup = @repository = Repository.new.commit

  def teardown = @repository.delete

  def test_builds_a_project_without_docs_into_a_front_page_that_says_so
    said = build

    assert_includes said, "rdoculous: leaving out trunk, which has nothing to document\n"
    assert_equal %w[created.rid index.html index.md libraries llms.txt], children
    assert_includes page("index.html"), "<h1>#{project_name} documentation</h1>\n<p>#{NOTICE}</p>"
    assert_equal ["# #{project_name} documentation\n\n#{NOTICE}\n", "# #{project_name}\n\n#{NOTICE}\n"], [page("index.md"), page("llms.txt")]
  end

  def test_builds_a_folder_that_git_can_t_read_and_has_no_docs
    FileUtils.rm_rf(File.join(@repository.root, ".git"))

    assert_includes build, "leaving out trunk, which has nothing to document\n"
    assert_includes page("index.html"), NOTICE
  end

  def test_gives_that_page_its_canonical_address_and_leaves_the_project_s_template_aside
    configure %(name "Shop & Co"\nversion-index "docs/.front.erb"\ncanonical-root "https://example.com/"), "docs/.front.erb" => "<%= versions.first.folder %>\n"
    build

    assert_includes page("index.html"), "<h1>Shop &amp; Co documentation</h1>"
    assert_includes page("index.html"), %(<link rel="canonical" href="https://example.com/index.html">)
  end

  def test_leads_nowhere_near_a_trunk_without_docs_beside_a_release
    release
    %w[aliki folio kumiko].each do |theme|
      configure "theme #{theme}"
      build

      refute_includes children, "trunk", theme
      assert_empty links_to_trunk, theme
      assert_includes page("latest/index.html"), "Release 1.0.0.", theme
    end
  end

  def test_puts_the_front_page_at_a_root_that_trunk_has_nothing_for
    release
    configure "root trunk"
    build

    assert_includes page("index.html"), %(<a href="v1.0/index.html">v1.0.0 (latest)</a>)
    assert_includes page("latest/index.html"), "Release 1.0.0."
  end

  def test_puts_the_front_page_at_the_root_when_nothing_has_docs_for_it = ["root latest", "root trunk", "versions latest", "versions latest\nroot latest"].each do |settings|
    configure settings
    build

    assert_includes page("index.html"), NOTICE, settings
  end

  def test_says_that_there_are_no_docs_when_the_settings_leave_out_the_releases_that_have_some
    release
    configure "versions trunk\nroot trunk"
    build

    assert_includes page("index.html"), NOTICE
    refute_includes children, "latest"
  end

  def test_takes_the_highest_prerelease_into_latest_without_trunk_s_docs
    release("v2.0.0.rc1")
    { "minor" => "v2.0", "latest" => "latest", "latest-and-trunk" => "latest" }.each do |versions, folder|
      configure "versions #{versions}"
      build

      assert_includes page("latest/index.html"), "Release 2.0.0.rc1.", versions
      assert_includes page("index.html"), %(<a href="#{folder}/index.html">v2.0.0.rc1 (latest)</a>), versions
    end
  end

  def test_puts_the_highest_prerelease_at_the_root_without_trunk_s_docs
    release("v2.0.0.rc1")
    ["root latest", "root latest\nversions latest"].each do |settings|
      configure settings
      build

      assert_includes page("index.html"), "Release 2.0.0.rc1.", settings
    end
  end

  def test_lists_a_gem_without_docs_with_its_summary_and_no_version_and_leads_to_its_front_page
    configure %(gems "gems/*"), "gems/bare/#{SETTINGS}" => "", "gems/bare/bare.gemspec" => %(Gem::Specification.new { |spec| spec.summary = "Nothing yet" }\n)
    build

    assert_includes page("index.html"), %(<li><a href="bare/index.html">bare</a>\n<p>Nothing yet</p>\n</li>)
    assert_includes page("bare/index.html"), NOTICE
    assert_equal "# bare\n\n> Nothing yet\n\n#{NOTICE}\n", page("bare/llms.txt")
  end

  private def configure(settings, files = {}) = @repository.write(SETTINGS => "#{settings}\n", **files).commit

  private def release(tag = "v1.0.0")
    @repository.write("README.md" => "# Shop\n\nRelease #{tag.delete_prefix('v')}.\n").commit(tag:)
    FileUtils.rm(File.join(@repository.root, "README.md"))
    @repository.commit
  end

  private def build
    messages = StringIO.new
    FileUtils.rm_rf(site)
    status = RDoculous::CommandLine.new(out: StringIO.new, err: messages, folder: @repository.root).run(["build", "--output", site])

    assert_equal 0, status, messages.string
    messages.string
  end

  private def site = File.join(@repository.root, "tmp/site")

  private def project_name = File.basename(@repository.root)

  private def children = Dir.children(site).sort

  private def page(path) = File.read(File.join(site, path))

  # The links of every page and of every file for agents, in HTML and Markdown.
  private def links_to_trunk = Dir.glob("**/*.{html,md,txt}", base: site).flat_map { page(it).scan(/(?:href="|\]\()([^")]*)/).flatten }.grep(%r{(?:\A|/)trunk/})
end
