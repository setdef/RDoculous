# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  module SharedFiles
    module InTheSite
      def self.folder = SiteFolder::ROOT

      def self.parts(theme) = [Libraries.new, *theme.beside_versions]
    end
  end
end
