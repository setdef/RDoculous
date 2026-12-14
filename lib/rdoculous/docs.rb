# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:version, :files, :sections)
    include Part

    def self.of(version, files, look) = new(version:, files:, sections: look.sidebar.sections)

    def main_page = version.main_page

    def listing?(path) = super || Examples.source?(path)
  end
end
