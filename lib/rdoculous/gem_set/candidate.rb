# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Candidate < Data.define(:checkout, :file)
      def set = (GemSet.new(checkout:, file:) if gems?)

      private def gems? = file.layer.all("gems", 0).any?
    end
  end
end
