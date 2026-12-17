# frozen_string_literal: true

module RDoculous
  class Theme
    class Style < Data.define(:theme, :sheets)
      def files = [*theme.style_sheets, *sheets]

      def arguments = files.flat_map { ["--template-stylesheets", it] }

      def copied = with(sheets: yield(sheets))

      def linked(docs) = [*theme.linked_style_sheets(docs), *sheets.map { docs.join(File.basename(it)) }]

      DEFAULT = new(theme: Theme, sheets: [])
    end
  end
end
