# frozen_string_literal: true

require "fileutils"

module RDoculous
  class Libraries < Data.define(:folder)
    NAME = "libraries"

    FOLDER = File.expand_path(NAME, File.dirname(__FILE__))

    def initialize(folder: FOLDER) = super

    def write(site) = FileUtils.cp_r(folder, File.join(site, NAME))
  end
end
