# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class VersionPathsTest < Minitest::Test
  Version = Data.define(:label, :folder)

  def test_has_the_pages_and_the_other_files_and_not_the_pages_markdown_files
    version = Version.new(label: "v1.2.0", folder: RDoculous::SiteFolder.new(["v1.2"]))
    paths = RDoculous::VersionPaths.of(version, Set["docs/guide_md.html"], %w[docs/guide_md.md docs/logo.svg llms.txt])

    assert_equal ["v1.2.0", "v1.2", %w[docs/guide_md.html docs/logo.svg llms.txt]], [paths.label, paths.folder.path, paths.paths]
  end
end
