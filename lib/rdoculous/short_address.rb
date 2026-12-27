# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ShortAddress
    def http_url = (name = short_name) ? RDoc::TopLevel.new(name).http_url : super

    # RDoc makes a file without a store only for its address.
    private def short_name = store&.short_name(self)
  end
end
