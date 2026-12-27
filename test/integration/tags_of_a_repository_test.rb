# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "../test_helper"
require_relative "../support/repository"

class TagsOfARepositoryTest < Minitest::Test
  def test_lists_each_tag_of_the_repository = assert_equal %w[nightly url/v1.0.0 v1.0.0], tags(%w[v1.0.0 url/v1.0.0 nightly]).sort

  def test_lists_a_tag_whose_name_isn_t_ascii = assert_equal ["caf\u00e9/v1.0.0"], RDoculous::ReleaseTags.of(["caf\u00e9/v*"]).among(tags(["caf\u00e9/v1.0.0"])).map(&:name)

  private def tags(names)
    repository = Repository.new.commit
    names.each { repository.git("tag", it) }
    RDoculous::Git.new(repository.root).tags
  ensure
    repository&.delete
  end
end
