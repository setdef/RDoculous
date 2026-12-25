# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class LeadingCommentTest < Minitest::Test
  HEADER = <<~RUBY
    #!/usr/bin/env ruby
    # frozen_string_literal: true

    #--
    # SPDX-License-Identifier: MIT-0
    #++

  RUBY

  def test_is_the_comment_before_the_code = assert_equal "Prints the cart.\n\nRun it with ruby.", text("# Prints the cart.\n#\n# Run it with ruby.\n\nrequire \"shop\"\nputs Shop.cart\n")

  def test_skips_magic_comments_and_hidden_sections = assert_equal "Prints the cart.", text("#{HEADER}# Prints the cart.\nputs 1\n")

  def test_is_the_comment_above_a_class_after_the_code_it_needs = assert_equal "A cart.", text("require \"shop\"\n\n# A cart.\nclass Cart\nend\n")

  def test_is_the_comment_above_a_module = assert_equal "The shop.", text("require \"shop\"\n# The shop.\n\nmodule Shop\nend\n")

  def test_is_the_comment_above_a_class_inside_a_module = assert_equal "A cart.", text("module Shop\n  # A cart.\n  class Cart\n  end\nend\n")

  def test_is_the_comment_above_a_constant = assert_equal "Picks a mode.", text("require \"shop\"\n\n# Picks a mode.\n\nMODES = %w[a b].freeze\nputs MODES.sample\n")

  def test_is_the_comment_above_a_constant_in_a_module = assert_equal "The modes.", text("require \"shop\"\n# The modes.\nShop::MODES = %w[a b].freeze\n")

  def test_leaves_out_a_comment_above_a_comparison = assert_equal "", text("require \"shop\"\n# Checks the mode.\nMODE == 1\n")

  def test_is_the_whole_comment_above_a_class_inside_a_module = assert_equal "A cart.\n\nIt holds items.", text("module Shop\n  # A cart.\n  #\n  # It holds items.\n  class Cart\n  end\nend\n")

  def test_is_a_comment_on_the_last_line_with_no_newline = assert_equal "Prints the cart.", text("require \"shop\"\n# Prints the cart.")

  def test_is_the_comment_after_a_line_of_spaces_before_the_code = assert_equal "Prints the cart.", text("\t\n# Prints the cart.\nputs 1\n")

  def test_is_a_whole_comment_apart_from_the_code = assert_equal "Prints the cart.\n\nRun it with ruby.", text("require \"shop\"\n\n# Prints the cart.\n#\n# Run it with ruby.\n\nputs 1\n")

  def test_is_a_comment_apart_from_the_code_by_a_line_of_spaces = assert_equal "Prints the cart.", text("require \"shop\"\n# Prints the cart.\n  \nputs 1\n")

  def test_is_the_first_of_those = assert_equal "The shop.", text("# The shop.\nmodule Shop\n  # A cart.\n  class Cart\n  end\nend\n")

  def test_is_a_comment_apart_from_the_code_after_the_first_line = assert_equal "Prints the cart.", text("require \"shop\"\n\n# Prints the cart.\n\nputs Shop.cart\n")

  def test_is_a_comment_at_the_end_after_the_code = assert_equal "Prints the cart.", text("require \"shop\"\n# Prints the cart.\n")

  def test_leaves_out_an_indented_comment_apart_from_the_code = assert_equal "", text("def run\n  # Prints the cart.\n\n  puts 1\nend\n")

  def test_is_the_comment_above_a_class_after_a_blank_line_inside_a_module = assert_equal "A cart.", text("module Shop\n  # A cart.\n\n  class Cart\n  end\nend\n")

  def test_is_the_comment_above_a_class_whatever_the_spaces_before_its_name = assert_equal "A cart.", text("require \"shop\"\n# A cart.\nclass  Cart\nend\n")

  def test_is_the_comment_above_a_constant_with_no_space_before_its_value = assert_equal "The modes.", text("require \"shop\"\n# The modes.\nMODES=%w[a b].freeze\n")

  def test_leaves_out_a_comment_above_a_line_that_names_a_class_later = assert_equal "", text("require \"shop\"\n# Prints.\nputs \"class Cart\"\n")

  def test_leaves_out_a_comment_after_code_that_ends_in_a_comment = assert_equal "", text("require \"shop\" # The shop.\n# Prints.\nputs 1\n")

  def test_leaves_out_a_comment_apart_from_the_code_with_an_indented_line = assert_equal "", text("require \"shop\"\n# Prints\n  # the cart.\n\nputs 1\n")

  def test_leaves_out_a_comment_on_the_code_after_the_first_line = assert_equal "", text("require \"shop\"\n\n# Prints the cart.\nputs Shop.cart\n")

  def test_leaves_out_a_comment_inside_a_method = assert_equal "", text("def run\n  # Prints the cart.\n  puts 1\nend\n")

  def test_leaves_out_a_comment_at_the_end_of_a_line = assert_equal "", text("require \"shop\" # The shop.\nclass Cart\nend\n")

  def test_passes_over_comments_with_no_text = assert_equal "A cart.", text("#{HEADER}require \"shop\"\n# A cart.\nclass Cart\nend\n")

  def test_leaves_out_a_line_of_a_heredoc_that_starts_with_a_hash = assert_equal "", text("require \"shop\"\nputs <<~TEXT\n# Shop\n\nTEXT\n")

  def test_leaves_out_an_embedded_document = assert_equal "", text("=begin\n# Notes.\n=end\nputs 1\n")

  def test_is_the_whole_comment_of_a_file_with_no_code = assert_equal "Notes.", text("# Notes.\n")

  def test_is_empty_without_a_comment = assert_equal "", text("puts 1\n")

  def test_includes_the_text_that_its_caller_gives_for_the_file = assert_equal "The cart.\n  Ships free.", text("# The cart.\n#   :include: notes.txt\nputs 1\n", -> (file, indent) { "#{indent}Ships free." if file == "notes.txt" })

  def test_is_in_rdoc_markup_without_a_directive = assert_equal "rdoc", markup("# Prints the cart.\nputs 1\n")

  def test_is_in_rdoc_markup_without_a_comment = assert_equal "rdoc", markup("puts 1\n")

  def test_is_in_the_markup_its_directive_gives = assert_equal "markdown", markup("# :markup: Markdown\n# Prints the cart.\nputs 1\n")

  def test_leaves_the_directive_out_of_its_text = assert_equal "Prints the cart.", text("# :markup: markdown\n# Prints the cart.\nputs 1\n")

  def test_is_in_the_markup_the_first_comment_of_the_file_gives = assert_equal "markdown", markup("\n# :markup: markdown\n\nrequire \"shop\"\n# A cart.\nclass Cart\nend\n")

  def test_is_in_the_markup_of_its_own_directive_before_the_first_comment_s = assert_equal "tomdoc", markup("# :markup: markdown\n\nrequire \"shop\"\n# :markup: tomdoc\n# A cart.\nclass Cart\nend\n")

  def test_is_in_rdoc_markup_when_code_comes_before_the_first_comment = assert_equal "rdoc", markup("require \"shop\"\n# :markup: markdown\n\n# A cart.\nclass Cart\nend\n")

  def test_gives_rdoc_the_example_and_the_line_it_warns_about
    warning = assert_raises(Minitest::UnexpectedWarning) { text("#{HEADER}# The cart.\n# :call-seq:\n#   cart.total\n# Totals it.\nputs 1\n") }

    assert_equal "examples/cart.rb:9 Multiline directive :call-seq: should end with a blank line.\n", warning.message
  end

  private def markup(source, including = -> (_file, _indent) { flunk "Included a file" }) = RDoculous::LeadingComment.new(source, "examples/cart.rb", including).markup

  private def text(source, including = -> (_file, _indent) { flunk "Included a file" }) = RDoculous::LeadingComment.new(source, "examples/cart.rb", including).text
end
