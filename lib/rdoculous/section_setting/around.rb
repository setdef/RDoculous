# frozen_string_literal: true

module RDoculous
  class SectionSetting
    class Around < Data.define(:mode)
      TOP = new(mode: nil)
    end
  end
end
