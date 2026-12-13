# frozen_string_literal: true

require_relative "test_helper"

class StandaloneTest < Minitest::Test
  GUIDES = RDoculous::Standalone.new(folders: %w[docs], title: "Guides")

  FILES = { "docs/README.md" => "# The guides\n", "docs/how-to/release.md" => "Steps.\n" }.freeze

  def test_reads_its_files_from_its_root = assert_equal({ "README.md" => "# The guides\n", "how-to/release.md" => "Steps.\n" }, GUIDES.inside(FILES))

  def test_has_each_page_at_its_path_in_the_version = assert_equal "docs/how-to/release_md.html", GUIDES.at("docs/how-to/release.md")

  def test_reads_a_path_from_its_root = assert_equal "how-to/release.md", GUIDES.within("docs/how-to/release.md")
end
