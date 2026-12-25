# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class RubyColors < Data.define(:text, :language)
      def to_s = %(<pre lang="#{language}"><code>#{RDoc::TokenStream.to_html(RDoc::Parser::RubyColorizer.colorize(text))}</code></pre>\n)
    end
  end
end
