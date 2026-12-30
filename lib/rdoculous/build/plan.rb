# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Build
    class Plan < Data.define(:checkout, :order)
      def kind = of_a_gem || of_a_set || of_a_project(Project.of(checkout, file))

      private def of_a_gem = order.set_above(checkout)&.then { of_a_project(gem_of(it)) }

      private def gem_of(above) = above.project(checkout, order.file(checkout, SettingPlaces::OF_THE_SET))

      private def of_a_set = GemSet::Candidate.new(checkout:, file:).set&.then { GemSet::Build.new(set: it, order:) }

      private def of_a_project(project) = OfAProject.new(project:, order:)

      private def file = order.file(checkout, SettingPlaces::OfAProject)
    end
  end
end
