# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Listing
    module Gathering
      # RDoc drops files of some types, such as .erb and .yml, also ones that its
      # arguments give.
      def remove_unparseable(files) = super.merge(files.select { |path, _| listed?(path) })

      # RDoc passes over a file that isn't text.
      def parse_file(filename) = super.tap { @store.leave_page_out(relative_path_for(filename)) if !it && listed?(filename) }

      private def listed?(path) = @options.part.listing?(relative_path_for(path))
    end
  end
end
