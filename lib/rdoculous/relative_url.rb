# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  module RelativeUrl
    def self.between(page, path) = RDoc::Markup::ToHtml.gen_relative_url(page, path)
  end
end
