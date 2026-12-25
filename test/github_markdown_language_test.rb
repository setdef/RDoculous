# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class GitHubMarkdownLanguageTest < Minitest::Test
  def test_is_the_first_word_of_the_info_string_in_lowercase = assert_equal "json", language("JSON title=a").to_s

  def test_is_colored_when_named = assert_predicate language("json"), :colored?

  def test_isn_t_colored_when_the_browser_draws_it = refute_predicate language("Mermaid"), :colored?

  def test_isn_t_colored_without_a_name = assert_same false, language("").colored?

  def test_is_ruby_by_each_name_linguist_gives_ruby = %w[ruby jruby macruby rake rb rbx].each { assert_predicate language(it), :ruby?, it }

  def test_isn_t_ruby_by_another_name = refute_predicate language("python"), :ruby?

  def test_isn_t_ruby_without_a_name = assert_same false, language(" ").ruby?

  private def language(info) = RDoculous::GitHubMarkdown::Language.of(info)
end
