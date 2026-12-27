# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Run < Data.define(:look, :report)
    def render(part, root) = RunFolder.open { finished(part, part.stage(it).command(root)).store }

    private def finished(part, arguments) = invocation(part).run(arguments).tap { report.counts(it) }

    private def invocation(part) = Theme::Invocation.new(look.factory(part))
  end
end
