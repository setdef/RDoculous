# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class SectionAnchors < Data.define(:section, :constants, :attributes, :methods)
    def to_a = [section.legacy_aref, title, *lists.flat_map(&:to_a)].compact

    private def title = (section.aref if section.title)

    private def lists = section.aref.then { |aref| [MemberAnchors.new(aref:, constants:, attributes:), MethodAnchors.new(aref:, methods:)] }
  end
end
