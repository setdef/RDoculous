# frozen_string_literal: true

module RDoculous
  class Listing
    module Choice
      def for(top_level, content, options, stats) = options.listing_for?(top_level) ? Listing.new(top_level, content, options, stats) : super
    end
  end
end
