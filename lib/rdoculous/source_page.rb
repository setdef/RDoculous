# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "erb"

module RDoculous
  class SourcePage < Page
    def anchor_text(calls) = ERB::Util.h(calls.source(file))
  end
end
