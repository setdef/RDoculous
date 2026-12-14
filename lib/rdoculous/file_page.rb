# frozen_string_literal: true

module RDoculous
  class FilePage < Data.define(:file, :store)
    def path = main? ? Page::MAIN : store.find_text_page(file)&.http_url

    private def main? = store.options.main_page == file
  end
end
