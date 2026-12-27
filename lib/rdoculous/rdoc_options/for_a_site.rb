# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class RDocOptions
    class ForASite < Data.define(:options)
      def title = options.title

      def main_pages = [options.main_page].compact.flat_map { [it, pages_folder.whole(it)] }

      def pages_folder = PagesFolder.at(options.page_dir || ".")

      def canonical_root = options.canonical_root

      def static_path = OptionPaths.new(paths: options.static_path)
    end
  end
end
