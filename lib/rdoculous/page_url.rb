# frozen_string_literal: true

module RDoculous
  class PageUrl < Data.define(:text, :path, :file)
    def from_page = RootUrl.new(text: FileUrl.new(text:, folder:).from_root, page: path).relative

    private def folder = (path == Page::MAIN) ? File.dirname(file.full_name) : "."
  end
end
