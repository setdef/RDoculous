# frozen_string_literal: true

module RDoculous
  class Pages
    def initialize(folder)
      @folder = folder
      @pages = Dir.glob("**/*.html", base: folder).to_h { [it, HtmlPage.read(folder, it)] }
    end

    def check_links
      broken = broken_links
      raise Error, broken.join("\n") unless broken.empty?
    end

    def broken_links = links.reject { it.leads_within?(self) }.map(&:to_s)

    def at(path) = @pages[path] || @pages[File.join(path, "index.html")]

    def file?(path) = !Url::OUTSIDE.match?(path) && File.file?(File.join(@folder, path))

    private def links = @pages.values.flat_map(&:links)
  end
end
