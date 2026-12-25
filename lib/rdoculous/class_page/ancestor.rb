# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module ClassPage
    class Ancestor < Data.define(:name, :page, :relation)
      def self.of(ancestor, relation)
        # RDoc gives a module or class that it hasn't read as its name.
        ancestor.is_a?(String) ? new(ancestor, nil, relation) : new(ancestor.full_name, (ancestor if ancestor.display?), relation)
      end

      def path = page&.path

      alias note relation
    end
  end
end
