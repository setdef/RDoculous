# frozen_string_literal: true

module RDoculous
  class CommittedFile < Data.define(:setting, :trunk)
    NAMES = %w[style-sheet version-index].freeze

    def self.faults(document, root)
      trunk = Trunk.new(git: Git.new(root))
      settings(document).filter_map { new(setting: it, trunk:).fault }
    end

    def self.settings(document) = Setting.by_name(document).fetch_values(*NAMES) { [] }.flatten

    def fault = (Fault.at(setting, complaint) unless trunk.read([path]).any?)

    private def complaint = "#{setting.name} takes the path of a plain file in the commit that HEAD points to, and #{path} isn't one"

    private def path = setting.string
  end
end
