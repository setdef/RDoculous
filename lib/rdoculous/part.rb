# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module Part
    def label = version.label

    def stage(folder) = Stage.new(folder:, files:, main_page:)

    def title(name) = "#{name} #{label}"

    def place(options) = options.tap { it.place(self) }

    def listing?(path) = sections.lists_file?(path)

    def surroundings = version.surroundings
  end
end
