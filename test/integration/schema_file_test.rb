# frozen_string_literal: true

require_relative "../test_helper"

class SchemaFileTest < Minitest::Test
  # Schema reads these rules alone, so a rule of KDL Schema's that its
  # schema gives beyond them would check nothing.
  READ = { "document" => %w[info node], "node" => %w[max value prop children], "value" => %w[min max type enum], "prop" => %w[required type enum], "children" => %w[node] }.freeze

  def test_s_schema_gives_only_rules_that_schema_reads
    document = Ferro::Kdl::KdlDocument.parse(File.read(RDoculous::Schema::FILE))
    rules = document.nodes.flat_map { rules_in(it) }

    assert_empty rules.uniq - READ.flat_map { |parent, children| children.map { [parent, it] } }
  end

  private def rules_in(node) = READ.key?(node.name.value) ? node.children&.nodes.to_a.flat_map { |child| [[node.name.value, child.name.value], *rules_in(child)] } : []
end
