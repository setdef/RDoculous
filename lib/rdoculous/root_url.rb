# frozen_string_literal: true

module RDoculous
  class RootUrl < Data.define(:text, :page)
    # Two slashes lead to another host, and one alone leads to no file.
    FROM_ROOT = %r{\A/(?<path>[^/?#][^?#]*)(?<rest>.*)}m

    def relative = (match = FROM_ROOT.match(text)) ? "#{from_page(match[:path].to_s)}#{match[:rest]}" : text

    private def from_page(path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)
  end
end
