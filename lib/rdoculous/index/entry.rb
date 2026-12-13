# frozen_string_literal: true

module RDoculous
  class Index
    class Entry < Data.define(:name, :href, :folder, :latest)
      def self.of(version, latest:)
        link = Switcher::Link.to(version, latest:, current: nil)
        new(name: link.label, href: link.path, folder: link.folder, latest: link.latest)
      end
    end
  end
end
