# frozen_string_literal: true

module RDoculous
  class Parts < Data.define(:version, :look, :files)
    def self.of(version, look) = new(version:, look:, files: version.files)

    def docs = Docs.of(version, files, look)

    def beside_docs(store) = [viewer(store), *sites(store)].reject(&:empty?)

    private def viewer(store) = ExampleViewer.of(version, files, ClassPages.new(store))

    private def sites(store) = look.sites.all.map { site(it, store) }

    private def site(standalone, store) = standalone.site(version:, files: look.sites.inside(standalone, documented), class_pages: ClassPages.new(store))

    private def documented = Examples.outside(files)
  end
end
