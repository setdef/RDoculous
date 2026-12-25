# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class VersionList < Data.define(:title, :versions)
      def blocks = LinkList.new(title:, links:).blocks

      private def links = versions.to_h { [it.folder.join(LlmsTxt::PATH), it.label] }
    end
  end
end
