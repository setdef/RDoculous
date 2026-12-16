# frozen_string_literal: true

module RDoculous
  module Checkout
    def self.at(folder, output: nil)
      GitCheckout.at(folder)
    rescue Git::Unavailable => error
      FolderCheckout.new(root: folder, output:, reason: error.message)
    end
  end
end
