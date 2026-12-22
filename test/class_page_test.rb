# frozen_string_literal: true

require_relative "test_helper"
require_relative "support/parsed"

class ClassPageMemberTest < Minitest::Test
  def test_codes_an_instance_method_with_a_hash = assert_equal "#brew", member(Parsed.method("brew")).code

  def test_codes_a_class_method_with_two_colons = assert_equal "::each", member(Parsed.method("each")).code

  def test_codes_a_constant_with_two_colons = assert_equal "::MAX", RDoculous::ClassPage::Constant.new(Parsed.kettle.constants.first).code

  def test_names_a_constant_s_entry_by_its_name = assert_equal "MAX", RDoculous::ClassPage::Constant.new(Parsed.kettle.constants.first).id

  def test_names_a_method_s_entry_by_its_id = assert_equal "method-i-brew", member(Parsed.method("brew")).id

  def test_codes_an_instance_attribute_with_a_hash = assert_equal "#capacity", attribute("capacity").code

  def test_signs_a_method_by_its_name_and_parameters = assert_equal [signature("<=>", "<=>(other)", nil)], member(Parsed.method("<=>")).signatures

  def test_takes_an_operator_s_arrow_for_part_of_its_name = assert_equal "(other)", member(Parsed.method("<=>")).signatures.first.arguments

  def test_signs_a_method_by_each_line_of_its_call_seq_without_the_receiver_with_its_result = assert_equal(
    [signature("brew", "brew(minutes: 3)", "cup"), signature("brew", "brew { |progress| ... }", "cup")],
    member(Parsed.method("brew")).signatures
  )

  def test_splits_a_line_at_its_last_arrow = assert_equal signature("fetch", "fetch(a => b)", "value"), RDoculous::ClassPage::Signature.of("fetch", "fetch(a => b) => value")

  def test_tells_a_call_seq_line_that_doesn_t_start_with_the_method_s_name = refute_predicate RDoculous::ClassPage::Signature.of("brew", "Kettle.new.brew"), :named?

  def test_tells_a_call_seq_line_that_starts_with_the_method_s_name = assert_predicate RDoculous::ClassPage::Signature.of("brew", "brew(leaves)"), :named?

  def test_splits_a_line_at_an_arrow_with_any_spaces_around_it = assert_equal signature("brew", "brew", "cup"), RDoculous::ClassPage::Signature.of("brew", "brew  ->  cup")

  def test_reads_a_line_without_the_spaces_around_it = assert_equal signature("brew", "brew(leaves)", "cup"), RDoculous::ClassPage::Signature.of("brew", "  brew(leaves) -> cup  ")

  def test_keeps_a_receiver_inside_the_arguments = assert_equal "brew(kettle.water)", RDoculous::ClassPage::Signature.of("brew", "brew(kettle.water)").call

  # A method that RDoc says has a call-seq, though it gives none, such as an
  # alias of a method documented in C.
  Seqless = Data.define(:name) do
    def singleton = false
    def call_seq = nil
    def has_call_seq? = true
  end

  def test_signs_a_method_with_an_empty_call_seq_by_its_name_alone = assert_equal [signature("brew", "brew", nil)], member(Seqless.new("brew")).signatures

  def test_notes_each_signature_of_a_method_after_its_sigil = assert_equal ["#brew(minutes: 3) -> cup", "#brew { |progress| ... } -> cup"], member(Parsed.method("brew")).notations

  def test_notes_an_attribute_and_a_constant_by_their_code = assert_equal [["#capacity"], ["::MAX"]], [attribute("capacity"), constant].map(&:notations)

  def test_remarks_on_a_method_that_isn_t_public = assert_equal [nil, "protected"], %w[brew history].map { member(Parsed.method(it)).remark }

  def test_remarks_on_how_an_attribute_is_declared = assert_equal ["attr_reader", nil], [attribute("capacity"), constant].map(&:remark)

  def test_has_the_types_that_rdoc_reads_beside_a_method = assert_equal ["(Integer) -> void"], member(Parsed.method("brew").tap { it.type_signature_lines = ["(Integer) -> void"] }).types

  def test_has_the_types_that_a_signature_file_gives
    method = Parsed.method("brew")
    method.store.define_singleton_method(:rbs_signature_for) { |code_object| ["() -> #{code_object.name}"] }

    assert_equal ["() -> brew"], member(method).types
  end

  def test_has_no_types_without_a_signature = assert_equal [[], []], [member(Parsed.method("brew")), constant].map(&:types)

  def test_names_each_attribute_s_access = assert_equal %w[attr_reader attr_writer attr_accessor], %w[capacity leaf temperature].map { attribute(it).access }

  private def member(code_object) = RDoculous::ClassPage::Routine.new(code_object)

  private def signature(name, call, result) = RDoculous::ClassPage::Signature.new(name:, call:, result:)

  private def constant = RDoculous::ClassPage::Constant.new(Parsed.kettle.constants.first)

  private def attribute(name) = RDoculous::ClassPage::Attribute.new(Parsed.attribute(name))
end

class ClassPageChapterTest < Minitest::Test
  def test_makes_a_chapter_of_each_section = assert_equal [nil, "Deprecated"], chapters.map { it.section.title }

  def test_groups_the_members_of_a_section_by_kind_and_visibility = assert_equal(
    ["Constants", "Attributes", "Class methods", "Instance methods", "Protected instance methods"],
    chapters.first.groups.map(&:title)
  )

  def test_gives_each_group_the_ids_aliki_gives_it = assert_equal(
    [["untitled-constants", nil], ["untitled-attributes", nil], %w[public-class-untitled-methods public-class-untitled-method-details]],
    chapters.first.groups.first(3).map { [it.heading, it.details] }
  )

  def test_marks_each_group_with_the_ruby_notation_of_its_members = assert_equal %w[:: # :: # #], chapters.first.groups.map(&:sigil)

  def test_leaves_out_a_group_without_members = assert_equal ["Instance methods"], chapters.last.groups.map(&:title)

  def test_lists_a_section_with_members_or_a_title = assert_equal [true, true], chapters.map(&:listed?)

  def test_leaves_a_section_without_members_or_a_title_out_of_the_contents = refute_predicate RDoculous::ClassPage::Chapter.all(Parsed.store.find_class_named("Teapot::Cup")).first, :listed?

  def test_holds_each_member_of_a_group_by_its_kind = assert_equal [RDoculous::ClassPage::Constant, RDoculous::ClassPage::Attribute, RDoculous::ClassPage::Routine], chapters.first.groups.first(3).map { it.members.first.class }

  private def chapters = RDoculous::ClassPage::Chapter.all(Parsed.kettle)
end

class ClassPageDescriptionTest < Minitest::Test
  def test_leaves_out_a_leading_heading_that_repeats_the_full_name = refute_includes description("# = Teapot::Kettle\n#\n# Heats water.\n"), "<h1"

  def test_leaves_out_a_leading_heading_that_repeats_the_last_name = refute_includes description("# = Kettle\n#\n# Heats water.\n"), "<h1"

  def test_keeps_the_text_after_the_heading_it_leaves_out = assert_includes description("# = Kettle\n#\n# Heats water.\n"), "<p>Heats water.</p>"

  def test_keeps_a_leading_heading_with_other_text = assert_includes description("# = Kettles\n#\n# Heats water.\n"), ">Kettles</a></h1>"

  def test_keeps_a_heading_after_the_text = assert_includes description("# Heats water.\n#\n# = Kettle\n"), "<code>Kettle</code></a></a></h1>"

  def test_keeps_a_comment_without_a_heading = assert_includes description("# Heats water.\n"), "<p>Heats water.</p>"

  private def description(comment)
    options = RDoc::Options.new
    store = RDoc::Store.new(options)
    RDoc::Parser::Ruby.new(store.add_file("lib/teapot.rb"), "module Teapot\n#{comment}class Kettle\nend\nend\n", options, RDoc::Stats.new(store, 0)).scan
    RDoculous::ClassPage::Description.new(store.find_class_named("Teapot::Kettle")).html
  end
end

class ClassPageAncestorsTest < Minitest::Test
  RUBY = <<~RUBY
    module Teapot
      # Strength.
      module Strength
      end

      # A vessel.
      class Vessel
      end

      # Heats water.
      class Kettle < Vessel
        include Comparable
        include Strength
        extend Enumerable
      end

      # Brews.
      module Brewing
        include Strength
      end
    end
  RUBY

  # Ruby's own order for this hierarchy, from Kettle.ancestors, is Kettle,
  # Strength, Comparable, Vessel, Object.
  def test_lists_a_class_s_ancestors_in_the_order_ruby_looks_methods_up = assert_equal(
    [["Teapot::Kettle", "this class"], ["Teapot::Strength", "included"], %w[Comparable included], ["Teapot::Vessel", "superclass"], %w[Object superclass]],
    ancestors("Teapot::Kettle").map { [it.name, it.relation] }
  )

  def test_links_the_ancestors_the_docs_have_pages_of_but_the_class_itself = assert_equal [false, true, false, true, false], ancestors("Teapot::Kettle").map { !it.page.nil? }

  def test_lists_the_modules_a_module_includes_as_included = assert_equal [["Teapot::Brewing", "this module"], ["Teapot::Strength", "included"]], ancestors("Teapot::Brewing").map { [it.name, it.relation] }

  def test_links_no_ancestor_the_docs_hide = assert_nil ancestors("Teapot::Kettle") { it.find_class_named("Teapot::Vessel").document_self = false }[3].page

  def test_lists_a_module_and_nothing_above_it = assert_equal [["Teapot::Strength", "this module"]], ancestors("Teapot::Strength").map { [it.name, it.relation] }

  private def ancestors(name)
    options = RDoc::Options.new
    store = RDoc::Store.new(options)
    RDoc::Parser::Ruby.new(store.add_file("lib/teapot.rb"), RUBY, options, RDoc::Stats.new(store, 0)).scan
    store.complete(:public)
    yield store if block_given?
    RDoculous::ClassPage::Ancestors.new(store.find_class_or_module(name)).to_a
  end
end

class ClassPageSummaryTest < Minitest::Test
  def test_gives_the_first_sentence_of_the_first_paragraph = assert_equal "Brews a cup.", summary("# Brews a cup. Then pours it.\n#\n# Raises.\n")

  def test_gives_the_text_without_its_markup = assert_equal "Adds a leaf to the pot.", summary("# Adds a +leaf+ to the <b>pot</b>.\n")

  def test_gives_a_paragraph_without_a_sentence_s_end_whole = assert_equal "Brews a cup of tea", summary("# Brews a cup\n# of tea\n")

  def test_keeps_a_period_inside_a_word = assert_equal "Reads v1.2 notes.", summary("# Reads v1.2 notes. Then stops.\n")

  def test_passes_over_a_list_before_the_first_paragraph = assert_equal "Brews a cup.", summary("# * green\n# * black\n#\n# Brews a cup.\n")

  def test_gives_an_empty_string_for_a_method_without_a_description = assert_equal "", summary("")

  private def summary(comment)
    options = RDoc::Options.new
    store = RDoc::Store.new(options)
    RDoc::Parser::Ruby.new(store.add_file("lib/teapot.rb"), "class Kettle\n#{comment}def brew = 1\nend\n", options, RDoc::Stats.new(store, 0)).scan
    RDoculous::ClassPage::Summary.of(store.find_class_named("Kettle").method_list.first).text
  end
end
