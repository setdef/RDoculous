# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:version, :files, :navigation, :sections)
    include Part

    def self.of(version, files, look) = new(version:, files: Examples.outside(files), navigation: look.examples_section(files), sections: look.sidebar.sections)

    def main_page = version.main_page

    def subtitle = nil

    def folders = []

    def class_pages = nil

    def root_index(_pages) = []

    # The docs of the version at the site's root go into the site's folder,
    # which exists before RDoc runs, and RDoc refuses a folder it didn't make
    # unless forced. Every other version's folder is new.
    def place(options) = super.tap { it.force_output = true }
  end
end
