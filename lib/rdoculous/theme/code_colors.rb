# frozen_string_literal: true

module RDoculous
  class Theme
    module CodeColors
      FOLDER = File.expand_path("code_colors", __dir__)

      STYLE_SHEET = "#{FOLDER}/code-colors.css"

      NOTICE = "#{FOLDER}/a11y-syntax-highlighting-license.txt"
    end
  end
end
