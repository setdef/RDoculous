# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class ClassPageAnchors < Data.define(:store)
    def to_h = classes.to_h { [it.path, ClassAnchors.new(it).to_a] }

    private def classes = store.all_classes_and_modules.select(&:display?)
  end
end
