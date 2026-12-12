# frozen_string_literal: true

module RDoculous
  class FileUrl < Data.define(:text, :folder)
    NO_PATH = Regexp.union(Url::ELSEWHERE, /\A(?:[?#]|\z)/)

    def from_root = from_folder? ? "/#{folder}/#{text}" : text

    private def from_folder? = folder != "." && !NO_PATH.match?(text)
  end
end
