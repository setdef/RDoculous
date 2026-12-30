# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Extras < Data.define(:set, :entries)
      def write(stage) = [ListFiles.new(set:), *ListPages.new(list:).to_a].each { it.write(stage) }

      private def list = List.new(set:, entries:)
    end
  end
end
