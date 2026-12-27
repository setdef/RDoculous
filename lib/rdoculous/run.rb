# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class Run < Data.define(:look, :report)
    def render(part, root) = Dir.mktmpdir { render_in(RealFolder.of(it).path, part, root) }

    # RDoc finds the folders that its options give from the current one.
    private def render_in(folder, part, root) = Dir.chdir(folder) { finished(part, part.stage(folder).command(root)).store }

    private def finished(part, arguments) = invocation(part).run(arguments).tap { report.counts(it) }

    private def invocation(part) = Theme::Invocation.new(look.factory(part))
  end
end
