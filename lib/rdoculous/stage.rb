# frozen_string_literal: true

module RDoculous
  class Stage
    def initialize(folder:, files:, main_page: MainPage::DEFAULT)
      @folder = folder
      @files = files
      @main_page = main_page
    end

    def command(into) = ["--output", into.to_s, "--force-output", "--quiet", *arguments]

    def arguments = ["--root", @folder, *@main_page.arguments(@files.keys), *Copy.new(@folder).write(@files)]
  end
end
