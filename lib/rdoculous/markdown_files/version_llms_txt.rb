# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class VersionLlmsTxt < Data.define(:edition, :look)
      def path = LlmsTxt::PATH

      def text = LlmsTxt.new(title: edition.title, summary: look.summary, lists:).text

      private def lists = edition.lists + VersionLists.beside(look)
    end
  end
end
