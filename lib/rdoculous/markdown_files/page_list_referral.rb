# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class PageListReferral < Referral
      private def lead = ", whose docs don't have this page: read "

      private def file = LlmsTxt::PATH

      private def name = "the list of their pages"
    end
  end
end
