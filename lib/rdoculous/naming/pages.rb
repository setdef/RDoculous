# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Naming
    class Pages < Data.define(:calls)
      def closes_other_sections? = false

      def folder(path) = calls.folder(path)

      def page(page) = page.anchor_text(calls)
    end
  end
end
