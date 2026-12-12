# frozen_string_literal: true

module RDoculous
  module BackLink
    TEMPLATE = Template.read("theme/back_link.html.erb")

    def self.id = "docs-section"

    def self.title = "Docs"

    def self.html(prefix) = TEMPLATE.result_with_hash(href: prefix.join(Page::MAIN).to_s)
  end
end
