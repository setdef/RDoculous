# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Folder < Data.define(:root, :path)
      REASONS = [Linked, Elsewhere, Bare].freeze

      def exist? = full_path.directory?

      def gem? = !exclusion

      def to_s = "#{path}, which #{exclusion}"

      def full_path = Pathname(root).join(path)

      def way = full_path.ascend.take_while { it != Pathname(root) }

      private def exclusion = REASONS.find { it.of?(self) }
    end
  end
end
