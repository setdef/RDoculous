# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class FirstFile < Data.define(:version, :site)
      FILE = Counterpart.path(Page::MAIN)

      def path = version.folder.join(FILE)

      def taken?
        # The site has the project's file at this path only when a page links to
        # it, which the version's files don't tell.
        projects.include?(File.binread(File.join(site, path)))
      end

      private def projects = version.copies([FILE]).values.map(&:b)
    end
  end
end
