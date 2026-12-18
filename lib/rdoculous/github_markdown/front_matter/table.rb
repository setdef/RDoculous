# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class FrontMatter
      class Table < Data.define(:rows)
        def html = "<table><tbody>#{rows.join}</tbody></table>"
      end
    end
  end
end
