# frozen_string_literal: true

require "fileutils"

module RDoculous
  class Libraries < Data.define(:source)
    NAME = "libraries"

    SOURCE = File.expand_path(NAME, File.dirname(__FILE__))

    def initialize(source: SOURCE) = super

    def write(site) = FileUtils.cp_r(source, File.join(site, NAME))
  end
end
