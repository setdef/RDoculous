# frozen_string_literal: true

module RDoculous
  module Part
    def stage(folder) = Stage.new(folder:, files:, main_page:)

    def title(name) = [name, label, *subtitle].join(" ")

    def into(root) = root.join(*folders)
  end
end
