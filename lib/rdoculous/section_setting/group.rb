# frozen_string_literal: true

module RDoculous
  class SectionSetting
    class Group < SectionSetting
      private def folders = around.folders
    end
  end
end
