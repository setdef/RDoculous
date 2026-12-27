# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module EscapedAddress
    def as_href(from_path) = PercentEscapes.write(super)
  end
end
