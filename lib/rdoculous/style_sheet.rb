# frozen_string_literal: true

module RDoculous
  class StyleSheet < Data.define(:setting, :root)
    def self.faults(document, root) = Setting.by_name(document).fetch("style-sheet", []).filter_map { new(setting: it, root:).fault }

    def fault = (Fault.at(setting, "style-sheet takes the path of a plain file in the commit that HEAD points to, and #{path} isn't one") unless trunk.read([path]).any?)

    private def path = setting.string

    private def trunk = Trunk.new(git: Git.new(root))
  end
end
