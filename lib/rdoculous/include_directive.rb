# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class IncludeDirective < Data.define(:name, :page, :path)
    def found = yield&.tap { raise outside unless root.holds?(it) }

    private def root = path.root

    private def outside = Error.new("#{root.relative(page)} includes #{name}, which is outside the version's files")
  end
end
