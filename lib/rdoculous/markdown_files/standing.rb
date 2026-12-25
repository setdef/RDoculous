# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class Standing < Data.define(:look)
      UNRELEASED = " This page documents unreleased code."

      def nodes(page)
        sentences = unreleased + referral(page)
        # The period ends the line's first words, which the sentences follow.
        sentences.empty? ? sentences : [Nodes.text("."), *sentences]
      end

      private def unreleased = switcher.shown.released? ? [] : [Nodes.text(UNRELEASED)]

      private def referral(page) = switcher.latest? ? [] : kind(page).new(look:, page:).nodes

      private def kind(page) = switcher.latest_file(page) ? SamePageReferral : PageListReferral

      private def switcher = look.switcher
    end
  end
end
