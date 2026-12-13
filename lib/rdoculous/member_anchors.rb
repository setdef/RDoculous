# frozen_string_literal: true

module RDoculous
  class MemberAnchors < Data.define(:aref, :constants, :attributes)
    def to_a = lists.flat_map(&:to_a)

    private def lists = members.map { |kind, ids| AnchorList.of("#{aref}-#{kind}", ids) }

    private def members = { "constants" => constants.map(&:name), "attributes" => attributes.map(&:aref) }
  end
end
