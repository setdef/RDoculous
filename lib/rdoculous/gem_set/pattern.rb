# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Pattern < Data.define(:text)
      OUTSIDE = %w[. ..].freeze

      def self.inside?(text) = new(text:).inside?

      def inside? = path.relative? && !leads_out?

      # The rest of RDoculous reads a pattern as fnmatch does.
      def cover?(folder) = Glob.match?(path.to_s, folder)

      def in(root) = Dir.glob(path.to_s, base: root).select { cover?(it) }

      private def leads_out? = OUTSIDE.include?(path.each_filename.first)

      # A slash at the end of the text, or a ./ at its start, matches no path.
      private def path = Pathname(text).cleanpath
    end
  end
end
