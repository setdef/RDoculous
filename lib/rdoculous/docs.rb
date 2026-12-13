# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:version, :files, :navigation, :sections, :elsewhere)
    include Part

    def self.of(version, files, look) = new(version:, files: look.documented(files), navigation: look.examples_section(files), sections: look.sections, elsewhere: look.elsewhere(files))

    def main_page = version.main_page

    def subtitle = nil

    def folders = []

    def class_pages = nil

    def root_index(_pages) = []

    def listed(pages) = sections.folders(pages + elsewhere)
  end
end
