# frozen_string_literal: true

module RDoculous
  class Example
    module Choice
      def for(top_level, content, options, stats) = (options.examples? && Example.ruby?(top_level.relative_name)) ? Example.new(top_level, content, options, stats) : super
    end
  end
end

RDoc::Parser.singleton_class.prepend(RDoculous::Example::Choice)
