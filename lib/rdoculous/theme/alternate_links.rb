# frozen_string_literal: true

module RDoculous
  class Theme
    module AlternateLinks
      PARTIAL = File.expand_path("_agent_links.rhtml", __dir__)

      BUTTON = File.expand_path("_copy.rhtml", __dir__)

      def generate
        super
        links.settle
      end

      def generate_index = links.write(Page::MAIN) { super }

      def generate_class(klass, template_file) = links.write(klass.path) { super }

      def generate_page(file) = links.write(file.path) { super }

      def assemble_template(body_file) = super(BodyTemplate.new(body_file))

      def alternate(out_file) = links.of(out_file.relative_path_from(outputdir).to_s)

      private def links = @links ||= alternates
    end
  end
end
