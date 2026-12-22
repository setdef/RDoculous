# frozen_string_literal: true

module RDoculous
  class Hosting < Data.define(:root, :ref)
    # Each host's folder for the files of a tag or a commit.
    HOSTS = { "github.com" => "blob", "gitlab.com" => "-/blob", "codeberg.org" => "src" }.freeze

    def file(path) = "#{root}/#{PercentEscapes.write(ref)}/#{PercentEscapes.write(path)}"

    def lines(excerpt) = "#{file(excerpt.path)}##{excerpt.ends.map { "L#{it}" }.join('-')}"
  end
end
