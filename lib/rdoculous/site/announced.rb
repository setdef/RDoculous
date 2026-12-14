# frozen_string_literal: true

module RDoculous
  class Site
    class Announced < Data.define(:reference, :label, :err)
      def folder = reference.folder

      def write(site)
        err.puts "rdoculous: building #{label}"
        reference.write(site)
      end
    end
  end
end
