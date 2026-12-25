# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Root
    NAMED = { "index" => FrontPage.new, "trunk" => TrunkDocs.new, "latest" => LatestDocs.new }.freeze
  end
end
