# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module SettingPlaces
    # One of these outside the block of gems would say nothing of the whole set.
    OF_ONE_GEM = Misplaced.new(names: %w[main-page exclude hide section call tags versions oldest-version root check-links], message: "%s is about one gem, so it goes inside the block of gems, or in the gem's file")

    OF_THE_SET = Misplaced.new(names: %w[gems gem-index], message: "%s is about a whole set of gems, and this file is one gem's, so it goes in the set's file")

    LIST = Misplaced.new(names: %w[gem-index], message: "%s is the template of a list of gems, and this file has no gems setting")
  end
end
