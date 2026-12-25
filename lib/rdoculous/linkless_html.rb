# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class LinklessHtml < RDoc::Markup::ToHtml
    def gen_url(_url, text) = text
  end
end
