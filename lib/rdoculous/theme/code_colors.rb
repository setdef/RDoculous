# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Theme
    module CodeColors
      FOLDER = File.expand_path("code_colors", __dir__)

      STYLE_SHEET = "#{FOLDER}/code-colors.css"

      NOTICE = "#{FOLDER}/a11y-syntax-highlighting-license.txt"
    end
  end
end
