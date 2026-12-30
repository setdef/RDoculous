# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Build
    class Plan < Data.define(:checkout, :order)
      def kind = around || of(GemSet.new(checkout:, file: file(SettingPlaces::OfAProject)))

      private def around = GemSet::Search.new(checkout:).nearest&.then { of_a_project(gem_of(it)) }

      private def gem_of(above) = above.project(checkout, file(SettingPlaces::OF_THE_SET))

      private def of(set) = set.gems? ? GemSet::Build.new(set:, order:) : of_a_project(Project.of(checkout, set.file))

      private def of_a_project(project) = OfAProject.new(project:, order:)

      private def file(places) = order.file(checkout, places)
    end
  end
end
