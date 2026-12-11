# frozen_string_literal: true

module RDoculous
  module UnparseableFiles
    # Wraps the scan of one file's parser, so a file that RDoc can't parse
    # leaves the file out and never stops the version.
    module Scanning
      def scan
        super
      rescue Error
        raise
      rescue => error
        @store.leave_out(@top_level.relative_name, error)
      end
    end

    def for(*) = super&.tap { it.extend(Scanning) }
  end
end

RDoc::Parser.singleton_class.prepend(RDoculous::UnparseableFiles)
