# frozen_string_literal: true

module RDoculous
  class Theme
    class Templated
      class ClassIndex < Data.define(:grouped, :prefix, :current)
        TEMPLATE = Template.read("theme/templated/class_index.html.erb")

        def html = list(top)

        def list(classes, namespace = nil) = TEMPLATE.result_with_hash(index: self, classes:, namespace:)

        def inner(klass) = grouped[klass.full_name]

        def open?(klass) = solo? || current.start_with?("#{klass.full_name}::")

        def href(klass) = "#{prefix}/#{klass.path}"

        def current?(klass) = klass.full_name == current

        private def top = grouped.fetch(nil, [])

        private def solo? = top.one?(&:display?)
      end
    end
  end
end
