# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class RDocImage < Data.define(:text)
    # RDoc::Markup::ToHtml#handle_RDOCLINK ends an image's source at the first
    # colon that no slash follows.
    SOURCE = %r{(?<=\Ardoc-image:)(?:[^:]|:/)*}

    def source = text[SOURCE]

    def map(&) = text.sub(SOURCE, &)
  end
end
