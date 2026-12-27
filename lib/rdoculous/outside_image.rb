# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class OutsideImage < Link
    def leads_within?(_pages) = false

    def to_s = "#{page} shows #{href}, which is outside the project's root"
  end
end
