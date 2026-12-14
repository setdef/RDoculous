# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:version, :files, :navigation, :sections)
    include Part

    def self.of(version, files, look) = new(version:, files:, navigation: look.examples_section(files), sections: look.sidebar.sections)

    def main_page = version.main_page

    def subtitle = nil

    def folders = []

    def class_pages = nil

    def root_index(_pages) = []

    def listing?(path) = super || Examples.source?(path)
  end
end
