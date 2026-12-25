# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class RoutineAnchors < Data.define(:routine)
    def self.all(routines) = routines.flat_map { new(it).to_a }

    def to_a = [routine.aref, ("#{routine.html_name}-source" if routine.token_stream)].compact
  end
end
