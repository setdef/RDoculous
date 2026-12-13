# frozen_string_literal: true

module RDoculous
  class CommittedFile < Data.define(:setting, :trunk)
    def self.faults(document, root)
      trunk = Trunk.new(git: Git.new(root))
      Setting.by_name(document).fetch("style-sheet", []).filter_map { new(setting: it, trunk:).fault }
    end

    def fault = (Fault.at(setting, complaint) unless trunk.read([path]).any?)

    private def complaint = "#{setting.name} takes the path of a plain file in the commit that HEAD points to, and #{path} isn't one"

    private def path = setting.string
  end
end
