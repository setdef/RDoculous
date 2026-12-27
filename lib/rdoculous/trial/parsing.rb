# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Trial
    module Parsing
      def parses_any?(options, arguments)
        take(options, arguments)
        # A file that RDoc can't parse is in what it returns, but not in its
        # store.
        parse_files(options.files).intersect?(store.all_files)
      end

      private def take(options, arguments)
        options.parse(arguments)
        options.finish
        self.options = options
        self.store = ::RDoc::Store.new(options)
      end
    end
  end
end
