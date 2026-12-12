# frozen_string_literal: true

module RDoculous
  module FolderGrouping
    TOP = "."

    def self.groups(examples) = examples.group_by(&:group).sort_by { |folder, _| [(folder == TOP) ? 1 : 0, folder] }.map { |folder, inside| group(folder, inside) }

    def self.group(folder, examples) = ExampleGroup.new(name: (File.basename(folder) unless folder == TOP), examples: examples.sort_by(&:path))
  end
end
