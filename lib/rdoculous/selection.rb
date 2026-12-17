# frozen_string_literal: true

module RDoculous
  class Selection < Data.define(:series, :oldest)
    def admitted(tags) = tags.select { oldest.admits?(it) }

    def folders(tags) = series.folders(tags)
  end
end
