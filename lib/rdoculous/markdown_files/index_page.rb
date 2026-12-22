# frozen_string_literal: true

module RDoculous
  module MarkdownFiles
    class IndexPage < Data.define(:index, :pages)
      def path = index.path

      def blocks = [Nodes.heading(1, [Nodes.text(index.full_name)]), list]

      private def list = ItemList.new(type: :bullet, items:).node

      private def items = index.entries.map { [Nodes.reference(url(it), it.plain_title)] }

      private def url(entry) = Counterpart.new(page: path, pages:).of(index.href(entry.path))
    end
  end
end
