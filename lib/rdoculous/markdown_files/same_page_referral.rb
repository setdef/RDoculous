# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module MarkdownFiles
    class SamePageReferral < Referral
      private def lead = ": read "

      private def file = look.switcher.latest_file(page).to_s

      private def name = "this page for #{latest.label}"
    end
  end
end
