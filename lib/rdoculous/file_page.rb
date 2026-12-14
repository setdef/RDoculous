# frozen_string_literal: true

module RDoculous
  class FilePage < Data.define(:file, :options)
    def path = main? ? Page::MAIN : (RDoc::TopLevel.new(file).http_url if paged?)

    private def main? = options.main_page == file

    private def paged? = FileLink::PAGE.match?(file) || options.listing?(file)
  end
end
