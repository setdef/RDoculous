# frozen_string_literal: true

module ByPath
  def self.folder(path) = path.join("/")

  def self.page(page) = page.file
end
