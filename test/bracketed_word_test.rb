# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require_relative "test_helper"

class BracketedWordTest < Minitest::Test
  CODE = %w[i 0 -1 7.1 1..3 n..-1 ... . :key Symbol Integer? *rows Symbol,String Reflection::Field i%size 'PORT' "HOME" '*.c' "/home/me" /.*/ s.env Date.today.wday #{k.inspect} STATE-NUM lib/#{name}.rb a:1 *.rb {a,b}/c.rb # person@example.com guide.md*].freeze

  # Someone may have meant some of these, and nothing in them tells.
  UNCLEAR = %w[i/2 w/h str/symb/int /path docs/ docs/guide ../LICENSE #write #method-i-price #class-CSV-label-Option+converters].freeze

  FILES = %w[guide.md docs/guide.md Shop/Cart.html ../notes.txt ./guide.rb /about.html README_md.html#set-up notes.TXT guía.md a%20b.png docs/guide.md@Set+up guide.html?page=2&all=1#top].freeze

  URLS = %w[https://example.com //example.com/a mailto:me@example.com link:guide.html rdoc-ref:Shop::Cart rdoc-label:here www.example.com].freeze

  def test_only_looks_like_a_link_with_code_in_the_brackets = assert_empty CODE.reject { lookalike(it) }

  def test_only_looks_like_a_link_with_a_slash_or_a_number_sign_alone_in_the_brackets = assert_empty UNCLEAR.reject { lookalike(it) }

  def test_is_a_link_with_a_file_s_path_or_name_in_the_brackets = assert_empty FILES.select { lookalike(it) }

  def test_is_a_link_with_a_url_in_the_brackets = assert_empty URLS.select { lookalike(it) }

  def test_reads_as_its_author_wrote_it = assert_equal "row[i]", lookalike("i")

  private def lookalike(target) = RDoculous::BracketedWord.new(word: "row", target:).lookalike
end
