# frozen_string_literal: true

module RDoculous
  class StandaloneSection < Section
    def site = Standalone.new(folders: pattern.folders, title: anchor_text)
  end
end
