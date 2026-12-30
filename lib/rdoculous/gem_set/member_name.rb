# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class MemberName < Data.define(:given, :folder, :head)
      def to_s
        name.in(head).to_s
      rescue Error
        # The build of the gem says what is wrong with its RDoc options.
        name.to_s
      end

      private def name = ProjectName.new(given:, fallback: folder.name)
    end
  end
end
