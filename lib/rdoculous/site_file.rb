# frozen_string_literal: true

module RDoculous
  class SiteFile < Data.define(:file)
    def folder = SiteFolder.new([file.path])

    def write(site) = folder.in(site).binwrite(file.text)
  end
end
