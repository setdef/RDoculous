# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class SiteFolder < Data.define(:names)
    ROOT = new(names: [])

    def path = names.join("/")

    def root? = names.empty?

    def in(site) = Pathname(site).join(*names)

    def occupied?(site) = !root? && self.in(site).exist?

    def join(page) = [*names, page].join("/")

    def copy_of(file) = join(File.basename(file))

    def root_from(prefix) = Pathname(prefix).join(*names.map { ".." })
  end
end
