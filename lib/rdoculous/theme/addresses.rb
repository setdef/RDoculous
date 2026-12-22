# frozen_string_literal: true

module RDoculous
  class Theme
    class Addresses < Data.define(:options, :look)
      # The head of the index asks a main page for its address, and without
      # one writes canonical_root itself, which is the folder's address until
      # then.
      def indexing(files)
        give(Page::MAIN) unless main_page?(files)
        yield
      ensure
        give("")
      end

      def added(page) = AddressedPage.new(page, look.address(page.path))

      private def main_page?(files) = files.any? { it.full_name == options.main_page }

      private def give(page) = (options.canonical_root = look.address(page))
    end
  end
end
