# frozen_string_literal: true

require "delegate"

module RDoculous
  class AddressedPage < SimpleDelegator
    attr_reader :canonical_url

    def initialize(page, canonical_url)
      super(page)
      @canonical_url = canonical_url
    end
  end
end
