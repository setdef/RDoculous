# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "fileutils"

module RDoculous
  class GemSet
    class GemSite < Data.define(:path)
      def name = File.basename(path)

      def in(folder) = with(path: File.join(folder, name))

      def entries(gem) = written? ? [Record.in(path, or_else: gem).entry(name)] : []

      def clear = FileUtils.rm_rf(path)

      def output = SiteInPlace.new(path:)

      private def written? = File.exist?(File.join(path, Page::MAIN))
    end
  end
end
