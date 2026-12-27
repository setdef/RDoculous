# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Listing
    module Choice
      def self.without_code(parser) = (parser if parser.class.include?(RDoc::Parser::Text))

      def for(top_level, content, options, stats)
        referenced = options.reference_from?(top_level)
        return Listing.new(top_level, content, options, stats, reference: (super if referenced)) if options.listing_for?(top_level)

        referenced ? super : Choice.without_code(super)
      end
    end
  end
end
