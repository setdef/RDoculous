# frozen_string_literal: true

module RDoculous
  class RoutineAnchors < Data.define(:routine)
    def self.all(routines) = routines.flat_map { new(it).to_a }

    def to_a = [routine.aref, ("#{routine.html_name}-source" if routine.token_stream)].compact
  end
end
