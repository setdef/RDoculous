# frozen_string_literal: true

module RDoculous
  class NoCanonicalRoot
    def address(_folder, _page = "") = nil

    def addressed? = false

    NONE = new.freeze
  end
end
