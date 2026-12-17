# frozen_string_literal: true

module RDoculous
  class Series < Data.define(:level)
    def folders(tags) = tags.group_by { level.of(it.version) }.to_h { |version, releases| [releases.fetch(0), version.folder] }
  end
end
