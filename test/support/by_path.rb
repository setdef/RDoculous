# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

module ByPath
  def self.folder(path) = path.join("/")

  def self.page(page) = page.file
end
