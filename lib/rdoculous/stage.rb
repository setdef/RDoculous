# frozen_string_literal: true

module RDoculous
  class Stage
    def initialize(folder:, files:)
      @folder = folder
      @files = files
    end

    def arguments = ["--root", @folder, *main_page, *Copy.new(@folder).write(@files)]

    private def main_page = [Sources.main_page(@files.keys)].compact.flat_map { ["--main", it] }
  end
end
