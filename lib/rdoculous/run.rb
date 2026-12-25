# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "tmpdir"

module RDoculous
  class Run < Data.define(:look)
    def render(part, root) = Dir.mktmpdir { document(part, part.stage(it), root) }

    private def document(part, stage, into) = Theme::Invocation.new(look.factory(part)).run(stage.command(into))
  end
end
