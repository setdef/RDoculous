# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class RubyColors < Data.define(:text, :language)
      def to_s = %(<pre lang="#{language}"><code>#{RDoc::TokenStream.to_html(RDoc::Parser::RubyColorizer.colorize(text))}</code></pre>\n)
    end
  end
end
