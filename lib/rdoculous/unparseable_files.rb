# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module UnparseableFiles
    # RDoc follows a page's lists to the end only as it writes the pages, when it's
    # too late to leave one out.
    def self.follow(file) = (file.parse(file.comment).table_of_contents if file.text?)

    module Scanning
      def scan
        super.tap { UnparseableFiles.follow(@top_level) }
      rescue Error
        # Such as an include from outside the version, which stops the build.
        raise
      rescue SystemStackError, StandardError => error
        @store.leave_out(@top_level.relative_name, error)
      end
    end

    def for(*) = super&.tap { it.extend(Scanning) }
  end
end
