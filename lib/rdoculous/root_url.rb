# frozen_string_literal: true

module RDoculous
  class RootUrl < Data.define(:text, :page)
    # A path that starts with one slash and goes on, as GitHub leads from the
    # root of the repository. Two slashes lead to another host, and a slash
    # that no path follows leads to the root, which has no file to copy.
    FROM_ROOT = %r{\A/(?<path>[^/?#][^?#]*)(?<rest>.*)\z}m

    def relative = text.sub(FROM_ROOT) { "#{from_page(Regexp.last_match(:path).to_s)}#{Regexp.last_match(:rest)}" }

    private def from_page(path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)
  end
end
