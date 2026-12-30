# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

module RDoculous
  class Error < StandardError
    def self.stop(lines) = (raise new(lines.join("\n")) unless lines.empty?)

    def status = 1

    def report_to(stream) = status.tap { stream.puts(report) }

    def report = message.each_line.map { "rdoculous: #{it}" }.join
  end

  class Mistake < Error
    def status = 2
  end
end
