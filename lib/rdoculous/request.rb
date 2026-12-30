# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Request < Data.define(:command, :values)
    def self.parse(arguments) = Line.new(arguments:).request

    def version? = values.key?("version")

    def output = values.fetch("output")

    def config = values["config"]
  end
end
