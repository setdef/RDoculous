# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "etc"

module RDoculous
  class Request < Data.define(:command, :values)
    def self.parse(arguments) = Line.new(arguments:).request.tap(&:jobs)

    def version? = values.key?("version")

    def output = values.fetch("output")

    def config = values["config"]

    def enough = values.key?("keep-going") ? :any? : :complete?

    def jobs = Jobs.new(text: values.fetch("jobs") { Etc.nprocessors.to_s }).to_i

    def folder = values.fetch("folder")
  end
end
