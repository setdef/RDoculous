# frozen_string_literal: true

module RDoculous
  class Listing
    module Choice
      def for(top_level, content, options, stats) = Listing.example?(top_level.relative_name, options) ? Listing.new(top_level, content, options, stats) : super
    end
  end
end
