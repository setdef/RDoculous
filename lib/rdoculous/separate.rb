# frozen_string_literal: true

module RDoculous
  module Separate
    def main_page = MainPage::DEFAULT

    def navigation = BackLink

    def empty? = files.empty?

    def root_index(pages) = [FolderIndex.new(pages, folders)]

    def listed(pages) = sections.folders(pages)
  end
end
