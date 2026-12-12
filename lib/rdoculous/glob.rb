# frozen_string_literal: true

module RDoculous
  module Glob
    def self.match?(pattern, path) = File.fnmatch?(pattern, path, File::FNM_PATHNAME | File::FNM_EXTGLOB)
  end
end
