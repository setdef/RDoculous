# frozen_string_literal: true

module RDoculous
  class Index
    TEMPLATE = Template.read("index.html.erb")

    def initialize(name:, switcher:)
      @name = name
      @switcher = switcher
    end

    def write(site) = File.write(File.join(site, "index.html"), TEMPLATE.result_with_hash(name: @name, switcher: @switcher))
  end
end
