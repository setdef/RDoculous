# frozen_string_literal: true

require_relative "test_helper"

class ExamplesSectionTest < Minitest::Test
  def test_takes_each_folder_under_examples_that_holds_a_readme_as_an_example = assert_equal(
    %w[app_all_events apps/todo apps/todo/lib],
    paths(readmes("app_all_events", "apps/todo", "apps/todo/lib"))
  )

  def test_takes_no_folder_without_a_readme_and_not_examples_itself = assert_equal(
    %w[apps/todo],
    paths("examples/README.md" => "# Examples\n", "examples/apps/todo/README.md" => "# Todo\n", "examples/apps/todo/app.rb" => "", "examples/apps/notes.md" => "# Notes\n")
  )

  def test_takes_no_folder_outside_examples_at_the_root = assert_empty paths("lib/examples/cart/README.md" => "# Cart\n", "doc/examples/cart/README.md" => "# Cart\n")

  def test_orders_titles_without_their_case_before_punctuation_sorts_them = assert_equal(
    [%w[Cart_v2 Cartz]], section("examples/cart/z/README.md" => "# Cartz\n", "examples/cart/v/README.md" => "# Cart_v2\n").groups.map { it.listed(RDoculous::TitleTrim).map(&:title) }
  )

  def test_titles_an_example_by_its_readme_s_first_heading_as_text = assert_equal ["The cart"], titles("examples/cart/README.md" => "Intro.\n\n# The *cart*\n\n## More\n")

  def test_titles_an_example_by_its_heading_s_characters_unescaped = assert_equal ["Q & A"], titles("examples/faq/README.md" => "# Q & A\n")

  def test_takes_an_example_s_title_from_the_page_it_has_in_github_s_markdown = assert_equal ["🎉 Done"], titles("examples/todo/README.md" => "# :tada: Done\n")

  def test_titles_an_example_whose_readme_has_no_heading_by_its_folder_s_name = assert_equal ["cart"], titles("examples/cart/README.md" => "Run app.rb.\n")

  def test_groups_examples_in_a_tree_by_the_folder_that_holds_them = assert_equal(
    [["Apps", %w[apps/chat apps/todo]], ["Todo", %w[apps/todo/lib]], ["Command lines", %w[command_lines/git command_lines/ls]], [nil, %w[cart]]],
    groups(readmes("cart", "apps/todo", "apps/chat", "command_lines/ls", "command_lines/git", "apps/todo/lib"))
  )

  def test_lists_examples_directly_in_examples_after_the_groups_without_a_title = assert_equal [[nil, %w[app_all_events cart]]], groups(readmes("cart", "app_all_events"))

  def test_titles_a_group_of_one_example_in_the_singular_form_of_its_name = assert_equal ["App"], section(readmes("app/todo")).groups.map(&:title)

  def test_titles_a_group_of_several_examples_in_the_plural = assert_equal ["Apps"], section(readmes("app/todo", "app/chat")).groups.map(&:title)

  def test_orders_examples_in_a_group_by_their_listed_titles = assert_equal(
    [%w[Alpha beta Gamma]],
    section("examples/apps/z/README.md" => "# Alpha App\n", "examples/apps/a/README.md" => "# Gamma\n", "examples/apps/m/README.md" => "# beta\n").groups.map { it.listed(RDoculous::TitleTrim).map(&:title) }
  )

  def test_links_each_example_to_its_readme_s_page_in_the_viewer = assert_equal(
    ["./examples/apps/v1_0/README_md.html"],
    section(readmes("apps/v1.0")).groups.flat_map { it.listed(RDoculous::TitleTrim).map { it.href(Pathname(".")) } }
  )

  def test_asks_for_no_title_to_trim_in_a_group_without_one
    asked = []
    trimming = Object.new.tap { |spy| spy.define_singleton_method(:of) { |titles| RDoculous::TitleTrim.of(titles).tap { asked << titles } } }
    section(readmes("cart")).groups.each { it.listed(trimming) }

    assert_equal [[]], asked
  end

  def test_is_empty_without_examples = assert_predicate section("README.md" => "# Shop\n"), :empty?

  def test_lists_each_group_and_example_in_its_html = assert_equal(
    '<ul class="nav-list"><li><details open><summary>Apps</summary><ul class="link-list"><li><a href="../examples/apps/todo/README_md.html">Todo &amp; done</a></li></ul></details></li>' \
      '<li><a href="../examples/cart/README_md.html">Cart</a></li></ul>',
    section("examples/apps/todo/README.md" => "# Todo & done\n", "examples/cart/README.md" => "# Cart\n").html(Pathname("..")).delete("\n")
  )

  private def readmes(*folders) = folders.to_h { ["examples/#{it}/README.md", "# #{File.basename(it).capitalize}\n"] }

  private def section(files) = RDoculous::ExamplesSection.of(files, RDoculous::ExampleSettings::DEFAULT)

  private def paths(files) = section(files).groups.flat_map(&:examples).map(&:path).sort

  private def titles(files) = section(files).groups.flat_map(&:examples).map(&:title)

  private def groups(files) = section(files).groups.map { [it.title, it.examples.map(&:path).sort] }
end
