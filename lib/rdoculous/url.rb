# frozen_string_literal: true

module RDoculous
  class Url < Data.define(:text, :page)
    # A URL with a scheme, such as https: or mailto:, or one that starts
    # with /, leads off the folder of the pages, to wherever they're served.
    ELSEWHERE = %r{\A(?:[a-z][a-z\d+.-]*:|/)}i

    OUTSIDE = %r{\A\.\.(?:/|\z)}

    def elsewhere? = ELSEWHERE.match?(text)

    def target = path.empty? ? page : resolved

    def leads_to?(paths) = !elsewhere? && paths.include?(target)

    def from_root = "#{folder.join(written).cleanpath}#{text.delete_prefix(written)}"

    private def path = PercentEscapes.read(written)

    private def written = text.partition(/[?#]/).first

    private def resolved = folder.join(path).cleanpath.to_s

    private def folder = Pathname(File.dirname(page))
  end
end
