# frozen_string_literal: true

require "ferro/kdl"

module RDoculous
  class Schema
    FILE = File.expand_path("../../rdoculous.schema.kdl", File.dirname(__FILE__))

    def self.parse(text) = new(Rule.new(Ferro::Kdl::KdlDocument.parse(text).nodes.fetch(0)))

    def initialize(document) = @nodes = Node.all(document).to_h { [it.name, it] }

    def faults(document) = Setting.by_name(document).flat_map { |name, settings| rule(name).faults(settings) }.sort_by(&:place)

    private def rule(name) = @nodes.fetch(name) { Unnamed.new(name) }

    SETTINGS = parse(File.read(FILE))
  end
end
