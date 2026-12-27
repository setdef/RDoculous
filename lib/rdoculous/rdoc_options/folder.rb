# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    class Folder < Data.define(:path)
      def text = file.file? ? file.binread : ""

      def holding(text) = tap { file.binwrite(text) }

      # RDoc reads the file in the current folder, and no other, and finds a
      # fault in exclude only once it needs the patterns.
      def options = Dir.chdir(path) { Refusal.guard { RDoc::Options.load_options.tap(&:exclude) } }

      private def file = Pathname(path).join(PATH)
    end
  end
end
