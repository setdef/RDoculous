# frozen_string_literal: true

require "prism"

module RDoculous
  class Gemspec < Data.define(:text)
    # A summary that is one string written out.
    SUMMARY = Prism::Pattern.new("CallNode[name: :summary=, arguments: ArgumentsNode[arguments: [StringNode]]]")

    def summary = calls.map { StringArgument.new(call: it).line }.last

    private def calls = SUMMARY.scan(Prism.parse(text).value)
  end
end
