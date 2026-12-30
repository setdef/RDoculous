# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class GemSet
    class Complaints < Data.define(:set, :members)
      def stop = Error.stop(to_a)

      # A person hears of every mistake in any of the files at once.
      def to_a = alone + together

      private def alone = [set, Names.new(set:), *members.written].flat_map(&:complaints)

      # The settings of two files can be right alone, and wrong together.
      private def together = readable.flat_map(&:conflicts)

      private def readable = [set.outside, *members.written].select(&:readable?)
    end
  end
end
