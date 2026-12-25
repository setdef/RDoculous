# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class MethodAnchors < Data.define(:aref, :methods)
    def to_a = methods.flat_map { |type, visibilities| typed_lists(type, visibilities) }.flat_map(&:to_a)

    private def typed_lists(type, visibilities) = visibilities.map { |visibility, group| list("#{visibility}-#{type}", group) }

    private def list(kind, group) = AnchorList.new(headings: %w[method-details methods].map { "#{kind}-#{aref}-#{it}" }, ids: RoutineAnchors.all(group))
  end
end
