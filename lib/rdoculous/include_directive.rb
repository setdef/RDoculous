# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class IncludeDirective < Data.define(:name, :page, :path)
    def found = confined(yield)

    private def confined(file) = (root.confine(file) { outside } if file)

    private def root = path.root

    private def outside = "#{root.relative(page)} includes #{name}, which is outside the version's files"
  end
end
