# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:label, :files, :main_page)
    def title(name) = "#{name} #{label}"

    def into(root) = root

    def place(options) = options

    def stage(folder) = Stage.new(folder:, files:, main_page:)
  end
end
