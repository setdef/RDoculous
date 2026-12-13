# frozen_string_literal: true

module RDoculous
  module Part
    def label = version.label

    def stage(folder) = Stage.new(folder:, files:, main_page:)

    def title(name) = [name, label, *subtitle].join(" ")

    def into(root) = root.join(*folders)

    def place(options) = options.tap { it.place(self) }

    def listing?(path) = sections.lists_file?(path)
  end
end
