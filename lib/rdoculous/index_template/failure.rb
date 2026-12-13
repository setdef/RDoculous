# frozen_string_literal: true

module RDoculous
  class IndexTemplate
    class Failure < Data.define(:path, :error)
      def message = "#{place}#{error.message}"

      private def place = frame&.then { "#{path}:#{it.lineno}: " }

      private def frame = frames.find { it.path == path }

      private def frames = error.backtrace_locations.to_a
    end
  end
end
