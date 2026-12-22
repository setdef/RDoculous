# frozen_string_literal: true

module RDoculous
  class GitHubMarkdown
    class Field < Data.define(:element)
      # The type of the input that commonmarker writes for a task list item.
      TASK_ITEM_TYPE = "checkbox"

      def screen = (element.remove unless task_item?)

      private def task_item? = element["type"] == TASK_ITEM_TYPE && element.has_attribute?("disabled")
    end
  end
end
