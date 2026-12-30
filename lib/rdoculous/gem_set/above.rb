# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Above < Data.define(:set, :way)
      def self.at(checkout, way) = Candidate.new(checkout:, file: SettingsFile.in(checkout, name: way.up_to(SettingsFile::PATH))).set&.then { new(set: it, way:) }

      def covers? = set.covers?(way.down)

      def project(home, file) = member(home, file).tap { Complaints.new(set:, members: Members.new(all: [it])).stop }.project

      private def member(home, file) = set.member(way.down).at_home(home, file)
    end
  end
end
