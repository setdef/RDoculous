# frozen_string_literal: true

module RDoculous
  class ClassPageAnchors < Data.define(:store)
    def to_h = classes.to_h { [it.path, ClassAnchors.new(it).to_a] }

    private def classes = store.all_classes_and_modules.select(&:display?)
  end
end
