# frozen_string_literal: true

require "erb"

module RDoculous
  class PageTitle < Data.define(:path, :text)
    def html = heading || named

    private def heading = GitHubMarkdown::Choice::MARKDOWN.shared(text).title

    private def named = ERB::Util.h(File.basename(path, ".*"))
  end
end
