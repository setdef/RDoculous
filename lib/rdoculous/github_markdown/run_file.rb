# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class RunFile < Data.define(:store, :path)
      def page_text = file&.then { PageText.of(it) }

      private def file = in_run&.then { store.find_text_page(it) }

      private def in_run = (path.delete_prefix(run_root) if path.start_with?(run_root))

      private def run_root = store.options.in_version("")
    end
  end
end
