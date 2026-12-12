# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class RunFile < Data.define(:store, :path)
      def page_text = file&.then { PageText.of(it) }

      private def file = (store.find_text_page(from_root) if in_run?)

      private def in_run? = path.start_with?(run_root)

      private def from_root = path.delete_prefix(run_root)

      private def run_root = store.options.in_version("")
    end
  end
end
