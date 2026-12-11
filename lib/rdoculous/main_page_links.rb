# frozen_string_literal: true

module RDoculous
  module MainPageLinks
    def gen_url(url, text)
      file, mark, fragment = url.partition("#")
      return super unless main_page?(file)

      super("#{index}#{mark}#{fragment}", text)
    end

    private def main_page?(file) = linked(file) == @context.store.options.main_page

    private def index = RDoc::Markup::ToHtml.gen_relative_url(@from_path, "index.html")

    private def linked(file) = Pathname(File.dirname(@from_path)).join(file).cleanpath.to_s
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::MainPageLinks)
