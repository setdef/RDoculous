# frozen_string_literal: true

module RDoculous
  class NoOldestVersion
    def admits?(_tag) = true

    NONE = new.freeze
  end
end
