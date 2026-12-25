# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Docs < Data.define(:version, :files, :sections)
    include Part

    def self.of(version, files, look) = new(version:, files:, sections: look.sidebar.sections)

    def main_page = version.main_page
  end
end
