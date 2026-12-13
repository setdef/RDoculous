# frozen_string_literal: true

module RDoculous
  class StandaloneSite < Data.define(:version, :files, :class_pages, :standalone)
    include Part
    include Separate

    def sections = Sections::DEFAULT

    def subtitle = standalone.title

    def folders = standalone.folders
  end
end
