# frozen_string_literal: true

module RDoculous
  module VersionPage
    private def version_page = @context.store.options.in_version(@from_path)
  end
end

RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::VersionPage)
