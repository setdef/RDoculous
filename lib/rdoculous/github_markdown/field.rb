# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class GitHubMarkdown
    class Field < Data.define(:element)
      TASK_ITEM_TYPE = "checkbox"

      def screen = (element.remove unless task_item?)

      private def task_item? = element["type"] == TASK_ITEM_TYPE && element.has_attribute?("disabled")
    end
  end
end
