# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class FileTypes < Data.define(:extensions)
    NONE = new(extensions: [])

    RUBY = new(extensions: [".rb"])

    def self.of(setting) = new(extensions: setting.to_s.scan(/[^,\s]+/).map { ".#{it}" })

    def include?(path) = extensions.include?(File.extname(path)) && !Sources.page?(path)
  end
end
