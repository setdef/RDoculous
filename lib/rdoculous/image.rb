# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Image < Link
    def leads_within?(pages) = elsewhere? || pages.file?(target)

    def to_s = "#{page} shows #{href}, which leads nowhere"
  end
end
