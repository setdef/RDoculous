# frozen_string_literal: true

module RDoculous
  class Listing
    module Choice
      def for(top_level, content, options, stats) = (options.examples? && Listing.ruby?(top_level.relative_name)) ? Listing.new(top_level, content, options, stats) : super
    end
  end
end

RDoc::Parser.singleton_class.prepend(RDoculous::Listing::Choice)
