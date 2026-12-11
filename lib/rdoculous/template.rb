# frozen_string_literal: true

require "erb"

module RDoculous
  module Template
    def self.read(name) = ERB.new(File.read(File.expand_path(name, File.dirname(__FILE__))), trim_mode: "-")
  end
end
