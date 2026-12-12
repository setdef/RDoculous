# frozen_string_literal: true

require_relative "test_helper"

class SchemaTest < Minitest::Test
  def test_passes_settings_that_match_it = assert_empty faults(%(name "Shop"\ncheck-links #true\n))

  def test_passes_a_style_sheet = assert_empty faults(%(style-sheet "doc/custom.css"\n))

  def test_finds_a_style_sheet_of_the_wrong_type = assert_equal ["1: style-sheet takes a string, not #true"], faults("style-sheet #true\n")

  def test_finds_a_style_sheet_given_twice = assert_equal ["2: style-sheet is given 2 times, and RDoculous takes at most 1"], faults(%(style-sheet "a.css"\nstyle-sheet "b.css"\n))

  def test_passes_a_main_page = assert_empty faults(%(main-page "profile/README.md"\n))

  def test_finds_a_main_page_of_the_wrong_type = assert_equal ["1: main-page takes a string, not 7"], faults("main-page 7\n")

  def test_finds_a_main_page_given_twice = assert_equal ["2: main-page is given 2 times, and RDoculous takes at most 1"], faults(%(main-page "a.md"\nmain-page "b.md"\n))

  def test_passes_no_settings = assert_empty faults("")

  def test_finds_a_setting_it_doesn_t_name = assert_equal ["2: RDoculous has no setting named colour"], faults(%(name "Shop"\ncolour red\n))

  def test_finds_a_setting_given_more_often_than_it_allows = assert_equal ["2: name is given 3 times, and RDoculous takes at most 1"], faults(%(name a\nname b\nname c\n))

  def test_finds_a_value_of_the_wrong_type = assert_equal ["1: check-links takes a boolean, not \"yes\""], faults(%(check-links "yes"\n))

  def test_finds_a_setting_with_too_few_values = assert_equal ["1: check-links takes at least 1 argument"], faults("check-links\n")

  def test_finds_a_setting_with_too_many_values = assert_equal ["1: name takes at most 1 argument"], faults(%(name a b c\n))

  def test_counts_arguments_in_the_plural = assert_equal ["1: pair takes at least 2 arguments", "2: pair takes at most 2 arguments"], faults(%(pair a\npair a b c\n), schema: PAIR)

  def test_gives_the_least_and_the_most_a_value_takes_when_they_differ = assert_equal ["1: range takes at least 1 argument", "2: range takes at most 3 arguments"], faults(%(range\nrange a b c d\n), schema: RANGE)

  def test_lists_faults_in_the_order_of_their_lines_when_a_setting_comes_again_after_another = assert_equal(
    ["1: RDoculous has no setting named a", "2: RDoculous has no setting named b", "3: RDoculous has no setting named a"],
    faults(%(a\nb\na\n))
  )

  def test_finds_every_setting_unnamed_when_the_schema_names_none = assert_equal ["1: RDoculous has no setting named a"], faults("a\n", schema: RDoculous::Schema.parse("document {\n}\n"))

  def test_finds_a_property = assert_equal ["1: name can't have a property"], faults(%(name a lang=en\n))

  def test_finds_child_nodes = assert_equal ["2: name can't have child nodes"], faults(%(// A comment\nname a {\n  more b\n}\n))

  def test_lists_faults_in_the_order_of_their_lines = assert_equal(
    ["1: RDoculous has no setting named a", "2: name takes a string, not 1", "3: RDoculous has no setting named b"],
    faults(%(a\nname 1\nb\n))
  )

  # Schema reads these rules alone, so a rule of KDL Schema's that its
  # schema gives beyond them would check nothing.
  READ = { "document" => %w[info node], "node" => %w[max value], "value" => %w[min max type] }.freeze

  def test_s_schema_gives_only_the_rules_it_reads
    document = Ferro::Kdl::KdlDocument.parse(File.read(RDoculous::Schema::FILE))
    rules = document.nodes.flat_map { rules_in(it) }

    assert_equal READ.flat_map { |parent, children| children.map { [parent, it] } }.sort, rules.uniq.sort
  end

  PAIR = RDoculous::Schema.parse(<<~KDL)
    document {
        node pair {
            max 2
            value {
                min 2
                max 2
                type string
            }
        }
    }
  KDL

  RANGE = RDoculous::Schema.parse(<<~KDL)
    document {
        node range {
            max 2
            value {
                min 1
                max 3
                type string
            }
        }
    }
  KDL

  private def rules_in(node) = READ.key?(node.name.value) ? node.children&.nodes.to_a.flat_map { |child| [[node.name.value, child.name.value], *rules_in(child)] } : []

  private def faults(text, schema: RDoculous::Schema::SETTINGS) = schema.faults(Ferro::Kdl::KdlDocument.parse(text)).map { it.report("x", text).delete_prefix("x:") }
end
