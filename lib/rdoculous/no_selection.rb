# frozen_string_literal: true

module RDoculous
  class NoSelection
    def admitted(_tags) = []

    def folders(_tags) = {}

    NONE = new.freeze
  end
end
