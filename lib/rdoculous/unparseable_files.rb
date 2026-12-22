# frozen_string_literal: true

module RDoculous
  module UnparseableFiles
    module Scanning
      def scan
        super
      rescue Error
        # Such as an include from outside the version, which stops the build.
        raise
      rescue => error
        @store.leave_out(@top_level.relative_name, error)
      end
    end

    def for(*) = super&.tap { it.extend(Scanning) }
  end
end
