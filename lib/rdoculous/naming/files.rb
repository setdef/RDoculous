# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "erb"

module RDoculous
  module Naming
    class Files < Data.define(:calls)
      def closes_other_sections? = true

      def folder(path) = called(AnchorText.folder(path))

      def page(page) = ERB::Util.h(called(page.named))

      private def called(anchor) = calls.apply(anchor).verbatim
    end
  end
end
