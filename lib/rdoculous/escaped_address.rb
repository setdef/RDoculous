# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module EscapedAddress
    def as_href(from_path) = PercentEscapes.write(super)

    def canonical_url = options.canonical_root&.then { File.join(it, PercentEscapes.write(path)) }
  end
end
