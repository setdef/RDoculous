# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0
#++

module RDoculous
  class Pages
    def initialize(folder, notes)
      @folder = folder
      @pages = Dir.glob("**/*.html", base: folder).to_set
      @links = notes.flat_map(&:links)
      @anchors = notes.map(&:anchors).reduce({}, :merge)
    end

    def check_links
      broken = broken_links
      raise Error, broken.join("\n") unless broken.empty?
    end

    def broken_links = Link.ordered(@links).reject { it.leads_within?(self) }.map(&:to_s)

    def anchors_at(path) = anchors_of(path) || anchors_of(File.join(path, "index.html"))

    def file?(path) = !Url::OUTSIDE.match?(path) && File.file?(File.join(@folder, path))

    private def anchors_of(path) = (@anchors.fetch(path) { Set.new } if @pages.include?(path))
  end
end
