# frozen_string_literal: true

module RDoculous
  class Error < StandardError
    def status = 1

    def report_to(stream) = status.tap { stream.puts(report) }

    def report = message.each_line.map { "rdoculous: #{it}" }.join
  end

  class Mistake < Error
    def status = 2
  end
end
