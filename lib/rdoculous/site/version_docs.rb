# frozen_string_literal: true

module RDoculous
  class Site
    class VersionDocs < Data.define(:look, :err)
      def parts(aside) = beside(SetAside.of(of(look.switcher.latest), aside))

      private def beside(latest) = by_folder.merge(latest.folder => latest).values

      private def by_folder = look.versions.to_h { [it.folder, of(it)] }

      private def of(version) = Announced.new(reference: Reference.new(look:, version:, err:), label: version.label, err:)
    end
  end
end
