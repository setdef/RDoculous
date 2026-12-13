# frozen_string_literal: true

module RDoculous
  class Standalone < Data.define(:folders, :title)
    def site(version:, files:, class_pages:) = StandaloneSite.new(version:, files: inside(files), class_pages:, standalone: self)

    def inside(files) = files.transform_keys { within(it) }

    def at(path) = File.join(*folders, RDoc::TopLevel.new(within(path)).http_url)

    def within(path) = path.delete_prefix(File.join(*folders, ""))
  end
end
