# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SiteFile < Data.define(:file)
    def folder = SiteFolder.new([file.path])

    def write(site) = folder.in(site).binwrite(file.text)
  end
end
