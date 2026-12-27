# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class IncludeDirective < Data.define(:name, :page, :path)
    def found
      supply
      confined(yield)
    end

    private def supply = root.supply(path.places(name, page))

    private def confined(file) = (root.confine(file) { outside } if file)

    private def root = path.root

    private def outside = "#{root.relative(page)} includes #{name}, which is outside the version's files"
  end
end
