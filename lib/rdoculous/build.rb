# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Build < Data.define(:request, :folder, :console)
    def run
      checkout = Checkout.at(folder, output:)
      checkout.announce(console)
      plan(checkout).kind.run
    end

    private def plan(checkout) = Plan.new(checkout:, order: order(checkout))

    private def order(checkout) = Order.new(request:, folder:, output:, console: RDocOpt.console(checkout.root, console))

    private def output = File.expand_path(request.output, folder)
  end
end
