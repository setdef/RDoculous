# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Checkout
    def self.at(folder, output:)
      GitCheckout.at(folder)
    rescue Git::Unavailable => error
      FolderCheckout.new(root: folder, output:, reason: error.message)
    end
  end
end
