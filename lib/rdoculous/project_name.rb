# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class ProjectName < Data.define(:given, :folder)
    def initialize(given:, folder: "") = super

    def in(version) = with(given: given || version.rdoc_options.title)

    def to_s = given || folder
  end
end
