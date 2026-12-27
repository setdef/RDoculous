# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class UrlPath < Data.define(:url)
    def to_s = url.partition(/[?#]/).first

    def replaced(path) = "#{path}#{url.delete_prefix(to_s)}"
  end
end
