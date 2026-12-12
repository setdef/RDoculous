# frozen_string_literal: true

module RDoculous
  class Docs < Data.define(:label, :files, :main_page)
    FOLDER = "."

    def title(name) = "#{name} #{label}"

    def folder = FOLDER

    def place(store) = store.tap { it.place(folder) }

    def stage(folder) = Stage.new(folder:, files:, main_page:)
  end
end
