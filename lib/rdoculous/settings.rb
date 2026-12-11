# frozen_string_literal: true

module RDoculous
  class Settings < Data.define(:name, :check_links)
    def self.of(document) = new(name: document.get_arg("name")&.as_string, check_links: document.get_arg("check-links")&.as_bool || false)

    DEFAULT = new(name: nil, check_links: false)

    def check_links? = check_links
  end
end
