# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "erb"

module RDoculous
  module Template
    def self.read(name) = File.expand_path(name, __dir__).then { of(it, File.read(it)) }

    def self.of(path, text) = ERB.new(String.new(text, encoding: Encoding::UTF_8), trim_mode: "-").tap { it.filename = path }
  end
end
