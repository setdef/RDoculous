# frozen_string_literal: true

require "fileutils"

module RDoculous
  class Libraries < Data.define(:folder)
    FOLDER = File.expand_path("libraries", File.dirname(__FILE__))

    def initialize(folder: FOLDER) = super

    def write(site) = FileUtils.cp_r(folder, File.join(site, "libraries"))
  end
end
