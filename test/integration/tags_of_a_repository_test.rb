# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

class TagsOfARepositoryTest < Minitest::Test
  def test_lists_each_tag_of_the_repository = assert_equal %w[nightly url/v1.0.0 v1.0.0], tags(%w[v1.0.0 url/v1.0.0 nightly]).sort

  def test_lists_a_tag_whose_name_isn_t_ascii = assert_equal ["caf\u00e9/v1.0.0"], RDoculous::ReleaseTags.of(["caf\u00e9/v*"]).among(tags(["caf\u00e9/v1.0.0"])).map(&:name)

  def test_lists_each_tag_whatever_git_s_column_settings_are = %w[column.tag column.ui].each do |setting|
    assert_equal %w[v1.0.0 v1.1.0], tags(%w[v1.0.0 v1.1.0], setting => "always").sort, setting
  end

  def test_tells_which_tags_hold_the_folder
    repository = Repository.new.write("README.md" => "# Shop\n", "gems/tea" => "A file.\n").commit(tag: "v0.1.0")
    FileUtils.rm(File.join(repository.root, "gems/tea"))
    repository.write("gems/tea/README.md" => "# Tea\n").commit(tag: "tea/v0.2.0")

    assert_equal [%w[tea/v0.2.0], %w[tea/v0.2.0 v0.1.0]], [File.join(repository.root, "gems/tea"), repository.root].map { holding(it).sort }
  ensure
    repository&.delete
  end

  def test_takes_a_tag_without_a_file_for_one_that_holds_the_root
    repository = Repository.new.commit(tag: "v0.1.0")

    assert_equal %w[v0.1.0], holding(repository.root)
  ensure
    repository&.delete
  end

  private def holding(folder) = RDoculous::Git::Tags.new(RDoculous::Git.new(folder)).holding_folder

  private def tags(names, settings = {})
    repository = Repository.new.commit
    settings.each { |name, value| repository.git("config", name, value) }
    names.each { repository.git("tag", it) }
    RDoculous::Git::Tags.new(RDoculous::Git.new(repository.root)).names
  ensure
    repository&.delete
  end
end
