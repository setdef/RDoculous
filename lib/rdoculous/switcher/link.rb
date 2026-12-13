# frozen_string_literal: true

module RDoculous
  class Switcher
    class Link < Data.define(:label, :folder, :latest, :current)
      LATEST = " (latest)"

      def self.to(version, latest:, current:)
        folder = version.folder
        new(label: version.label, folder:, latest: folder == latest.folder, current: folder == current&.folder)
      end

      def name = "#{label}#{LATEST if latest}"

      def href(root) = root.join(path).to_s

      def path = File.join(folder, "index.html")
    end
  end
end
