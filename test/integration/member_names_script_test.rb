# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "uri"
require_relative "../test_helper"

# No test runs the site's scripts, but Ruby can read the patterns that
# rdoculous.js finds a member's name in its id with, which a release of RDoc
# could break.
class MemberNamesScriptTest < Minitest::Test
  SOURCE = File.read(RDoculous::Theme::SCRIPT)
  MEMBER, FIRST, ESCAPE = %w[MEMBER FIRST ESCAPE].map { Regexp.new(SOURCE[%r{const #{it} = /(.+)/g?;}, 1]) }

  NAMES = %w[open open? open! open= Array DEBUG BE2 [] []= + - -@ * ** / % == =~ ! << <=> | ~ ` café écrire 日本].freeze

  def test_finds_the_name_of_each_method = NAMES.each { assert_equal ["i", it], found(RDoc::AnyMethod.new(it)) }

  def test_finds_the_name_of_a_class_method = assert_equal %w[c new], found(RDoc::AnyMethod.new("new", singleton: true))

  def test_finds_the_name_of_an_attribute = assert_equal %w[i size], found(RDoc::Attr.new("size", "R", ""))

  private def found(member)
    _, type, id = MEMBER.match(member.aref).to_a

    [type, URI.decode_uri_component(id.sub(FIRST, "%").gsub(ESCAPE, "%"))]
  end
end
