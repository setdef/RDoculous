# frozen_string_literal: true

require_relative "../test_helper"
require_relative "../support/steep_blind_spots"

# Fails on code that Steep 2.1.0 passes without checking it and reports
# nothing for, not even as a hint, so that no setting in the Steepfile can
# make steep check fail on it.
class SteepBlindSpotsTest < Minitest::Test
  ROOT = File.expand_path("../..", __dir__)

  def test_no_method_names_a_parameter_before_passing_the_rest_on_with_dots = assert_empty(Dir.glob("lib/**/*.rb", base: ROOT).flat_map do |path|
    SteepBlindSpots::NamedBeforeDots.new(path:, source: File.read(File.join(ROOT, path))).places
  end)

  def test_a_parameter_named_before_the_dots_is_found = assert_equal ["x.rb:2"], named_before_dots("x = 1\ndef call(name, ...) = name.size")

  def test_an_optional_parameter_before_the_dots_is_found = assert_equal ["x.rb:1"], named_before_dots("def call(name = nil, ...) = name")

  def test_one_on_a_singleton_method_without_parentheses_is_found = assert_equal ["x.rb:2"], named_before_dots("class A\n  def self.call name, ...\n    name\n  end\nend")

  def test_dots_alone_are_left_alone = assert_empty named_before_dots("def call(...) = target(1, ...)")

  def test_no_signature_declares_a_singleton_method_or_attribute_under_a_private_line = assert_empty(Dir.glob("sig/**/*.rbs", base: ROOT).flat_map do |path|
    SteepBlindSpots::SingletonUnderPrivate.new(path:, source: File.read(File.join(ROOT, path))).places
  end)

  def test_a_singleton_method_under_a_private_line_is_found = assert_equal ["x.rbs:5"], singleton_under_private("class A\n  def self.a: () -> void\n  private\n\n  def self.b: () -> void\nend")

  def test_a_singleton_attribute_under_a_private_line_is_found = assert_equal ["x.rbs:4"], singleton_under_private("class A\n  private\n\n  attr_reader self.a: Integer\nend")

  def test_one_in_a_class_inside_a_module_is_found = assert_equal ["x.rbs:4"], singleton_under_private("module A\n  class B\n    private\n    def self.b: () -> void\n  end\nend")

  def test_one_marked_private_itself_is_left_alone = assert_empty singleton_under_private("class A\n  private\n  private def self.b: () -> void\nend")

  def test_one_after_a_public_line_is_left_alone = assert_empty singleton_under_private("class A\n  private\n  public\n  def self.b: () -> void\nend")

  def test_one_in_a_class_inside_the_private_part_is_left_alone = assert_empty singleton_under_private("class A\n  private\n  class B\n    def self.b: () -> void\n  end\nend")

  def test_an_instance_method_under_a_private_line_is_left_alone = assert_empty singleton_under_private("class A\n  private\n  def b: () -> void\nend")

  private def named_before_dots(source) = SteepBlindSpots::NamedBeforeDots.new(path: "x.rb", source:).places

  private def singleton_under_private(source) = SteepBlindSpots::SingletonUnderPrivate.new(path: "x.rbs", source:).places
end
