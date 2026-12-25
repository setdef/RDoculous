# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SectionSetting
    class Around < Data.define(:mode, :folders)
      TOP = new(mode: nil, folders: [])

      def pattern(path) = PathPattern.new(text: File.join(*folders, path))
    end
  end
end
