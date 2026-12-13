# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:version, :files, :navigation, :sections)
    include Part

    def self.of(version, files, look) = new(version:, files: Examples.outside(files), navigation: look.examples_section(files), sections: look.sidebar.sections)

    def label = version.label

    def main_page = version.main_page

    def subtitle = nil

    def folders = []

    def class_pages = nil

    def examples? = false

    def root_index(_pages) = []
  end
end
