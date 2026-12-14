# frozen_string_literal: true

# A naming that names each folder and page by its path, so a test can tell
# which naming named it.
module ByPath
  def self.folder(path) = path.join("/")

  def self.page(page) = page.file
end
