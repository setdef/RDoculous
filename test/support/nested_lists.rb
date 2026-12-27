# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

# Text in RDoc's markup with lists inside lists. RuboCop's cops_style.adoc, which
# RDoc reads as such text, has 1,980 inside each other.
module NestedLists
  def self.of(depth) = Array.new(depth) { |level| "#{'  ' * level}* Tea\n" }.join
end
