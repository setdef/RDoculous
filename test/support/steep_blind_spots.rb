# frozen_string_literal: true

require "prism"
require "rbs"

# Code that Steep 2.1.0 passes without checking it, and reports nothing for.
# Each kind is made from a file's path and source, and lists the places
# in the file that are of its kind, as "path:line".
module SteepBlindSpots
  # A method that names a parameter before a ... that passes the rest on:
  # Steep checks nothing of what the method does with that parameter.
  NamedBeforeDots = Data.define(:path, :source) do
    def places = nodes(Prism.parse(source).value).select { named_before_dots?(it) }.map { "#{path}:#{it.location.start_line}" }

    private def named_before_dots?(node) = node.is_a?(Prism::DefNode) && node.parameters.then { |parameters|
      parameters&.keyword_rest.is_a?(Prism::ForwardingParameterNode) && [*parameters.requireds, *parameters.optionals].any?
    }

    private def nodes(node) = [node, *node.compact_child_nodes.flat_map { nodes(it) }]
  end

  # A singleton method or attribute that a signature declares after a
  # private line, with no public line between them and no private of its
  # own: RBS applies the line to instance methods and attributes alone, so
  # Steep takes it for public and passes a call to it from another class,
  # which Ruby refuses.
  SingletonUnderPrivate = Data.define(:path, :source) do
    def places = declarations.flat_map { found_in(it) }.map { "#{path}:#{it.location.start_line}" }

    private def declarations = RBS::Parser.parse_signature(RBS::Buffer.new(name: path, content: source)).last

    private def found_in(declaration) = declaration.respond_to?(:members) ? declaration.members.slice_before { visibility_line?(it) }.flat_map { found_in_part(it) } : []

    private def found_in_part(part) = part.flat_map { found_in(it) } + (part.first.is_a?(RBS::AST::Members::Private) ? part.select { singleton_without_visibility?(it) } : [])

    private def visibility_line?(member) = member.is_a?(RBS::AST::Members::Private) || member.is_a?(RBS::AST::Members::Public)

    private def singleton_without_visibility?(member) = (member.is_a?(RBS::AST::Members::MethodDefinition) || member.is_a?(RBS::AST::Members::Attribute)) && member.kind == :singleton && member.visibility.nil?
  end
end
