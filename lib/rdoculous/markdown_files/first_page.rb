# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class FirstPage < Data.define(:link, :file)
      def entry = [url, link.name]

      private def url = file.taken? ? link.path : file.path
    end
  end
end
