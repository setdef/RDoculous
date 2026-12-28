# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: MIT-0

require "cgi/escape"

# What a browser would run or load of some HTML, read as a browser reads a page.
# selma can't be the judge of this, since a test asks whether it misread.
class LiveHtml
  # A comment, what a browser makes a comment of, or a tag.
  TOKEN = %r{<!--(?:-?>|.*?(?:--!?>|\z))|<(?:[!?]|/[^a-z>])[^>]*>?|<(?<slash>/?)(?<name>[a-z][^\s/>]*)(?<rest>(?:[\s/]|[^\s/>](?:\s*=\s*(?:"[^"]*"|'[^']*'|[^\s>"'][^\s>]*))?)*+)>}im

  ATTRIBUTE = %r{(?<name>[^\s/=]+)(?:\s*=\s*(?:"(?<double>[^"]*)"|'(?<single>[^']*)'|(?<bare>[^\s"']+)))?}

  ELEMENTS = %w[script style svg math iframe frame object embed link meta base form].freeze

  # A browser takes tabs and line breaks out of a URL, and what comes before it.
  IGNORED = /\A[\x00-\x20]+|[\t\n\r]/

  SCRIPT = /\A(?:javascript|vbscript|data):/i

  def self.in(html) = html.to_enum(:scan, TOKEN).map { Regexp.last_match }.select { |tag| tag[:slash] == "" && live?(tag) }.map(&:to_s)

  def self.live?(tag) = ELEMENTS.include?(tag[:name].downcase) || attributes(tag[:rest]).any? { |name, value| name.match?(/\Aon/i) || SCRIPT.match?(CGI.unescapeHTML(value).gsub(IGNORED, "")) }

  def self.attributes(rest) = rest.to_enum(:scan, ATTRIBUTE).map { Regexp.last_match.then { |found| [found[:name], (found[:double] || found[:single] || found[:bare]).to_s] } }
end
