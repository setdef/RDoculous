# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require "stringio"
require_relative "../test_helper"
require_relative "../support/repository"

class MarkdownFrontPageTest < Minitest::Test
  # A version whose site folder has +written+ as index.md, and whose project has
  # +file+ there, or no such file for nil.
  Version = Data.define(:label, :minor, :written, :file) do
    def folder = RDoculous::SiteFolder.new([minor])
    def copies(paths) = file ? paths.to_h { [it, file] } : {}
    def summary = nil
  end

  def setup = @site = Dir.mktmpdir("rdoculous-markdown-front-page-test-")

  def teardown = FileUtils.rm_rf(@site)

  def test_leads_to_the_markdown_file_of_each_version_s_first_page_marking_the_latest = assert_equal(
    "# Shop documentation\n\n- [trunk](trunk/index.md)\n- [v1.2.1 (latest)](v1.2/index.md)\n",
    written(Version.new("trunk", "trunk", "ours", nil), Version.new("v1.2.1", "v1.2", "ours", nil))
  )

  def test_leads_to_the_page_whose_markdown_file_gave_way_to_a_file_of_the_project_s = assert_equal(
    "# Shop documentation\n\n- [trunk](trunk/index.html)\n- [v1.2.1 (latest)](v1.2/index.md)\n",
    written(Version.new("trunk", "trunk", "the project's \u00E9", "the project's \u00E9"), Version.new("v1.2.1", "v1.2", "ours", "the project's"))
  )

  def test_is_beside_the_front_page_of_a_site = in_site("") { |public| assert_equal "# Shop documentation\n\n- [trunk](trunk/index.md)\n- [v1.0.0 (latest)](v1.0/index.md)\n", File.read(File.join(public, "index.md")) }

  def test_is_beside_a_front_page_that_a_project_s_template_writes = in_site(%(version-index "front.erb"\n)) do |public|
    assert_equal "Mine", File.read(File.join(public, "index.html"))
    assert_path_exists File.join(public, "index.md")
  end

  def test_gives_way_to_docs_at_the_site_s_root = in_site("root trunk\n") { |public| assert_includes File.read(File.join(public, "index.md")), "The README." }

  private def written(*versions)
    versions.each { |version| version.folder.in(@site).tap(&:mkpath).join("index.md").binwrite(version.written) }
    switcher = RDoculous::Switcher.new(versions:, latest: versions.last, current: nil)
    RDoculous::MarkdownFiles::FrontPage.new(look: RDoculous::Theme::Look.new(project: RDoculous::ProjectName.at("shop", "Shop"), switcher:)).write(@site)
    File.read(File.join(@site, "index.md"))
  end

  private def in_site(settings)
    repository = Repository.new.write("README.md" => "# Shop\n\nThe README.\n", "front.erb" => "Mine", RDoculous::SettingsFile::PATH => %(name "Shop"\n#{settings})).commit(tag: "v1.0.0")
    public = File.join(@site, "public")
    RDoculous::Site.new(project: RDoculous::Project.of(RDoculous::Checkout.at(repository.root, output: "doc")), output: public, console: RDoculous::NoConsole::NONE).build
    yield public
  ensure
    repository&.delete
  end
end
