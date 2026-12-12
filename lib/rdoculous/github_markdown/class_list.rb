# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class ClassList < Data.define(:element, :allowed)
      def keep = kept.empty? ? element.remove_attribute("class") : element["class"] = kept.join(" ")

      private def kept = words & permitted

      private def permitted = allowed[element.tag_name].to_a

      private def words = element["class"].to_s.split
    end
  end
end
