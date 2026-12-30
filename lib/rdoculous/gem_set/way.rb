# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Way < Data.define(:top, :folder)
      def up_to(file) = Pathname(top).relative_path_from(folder).join(file).to_s

      def down = Pathname(folder).relative_path_from(top).to_s
    end
  end
end
