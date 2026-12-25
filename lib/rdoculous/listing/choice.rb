# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Listing
    module Choice
      def for(top_level, content, options, stats) = options.listing_for?(top_level) ? Listing.new(top_level, content, options, stats, reference: (super if Sources.reference?(top_level.relative_name))) : super
    end
  end
end
