# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "json"

module RDoculous
  class JsonFile < Data.define(:path)
    def exist? = File.exist?(path)

    def read = JSON.parse(File.read(path, encoding: Encoding::UTF_8), symbolize_names: true)

    def write(values) = File.write(path, JSON.generate(values))
  end
end
