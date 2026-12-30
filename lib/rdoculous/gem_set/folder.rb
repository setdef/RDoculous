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

      def gem? = REASONS.none? { it.of?(self) }

      def to_s = "#{path}, which #{REASONS.find { it.of?(self) }}"

      def full_path = Pathname(root).join(path)

      def way = full_path.ascend.take_while { it != Pathname(root) }
    end
  end
end
