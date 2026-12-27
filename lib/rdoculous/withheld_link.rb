# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class WithheldLink < Link
    def leads_within?(_pages) = false

    def to_s = "#{page} leads to #{href}, a hidden file, which isn't on the site because no .document lists it"
  end
end
