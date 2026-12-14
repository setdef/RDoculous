# frozen_string_literal: true

module RDoculous
  module Root
    NAMED = { "index" => FrontPage.new, "trunk" => TrunkDocs.new, "latest" => LatestDocs.new }.freeze
  end
end
