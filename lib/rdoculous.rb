# frozen_string_literal: true

#--
# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later
#++

require "rdoc"
require "zeitwerk"

loader = Zeitwerk::Loader.for_gem
loader.inflector.inflect("rdoculous" => "RDoculous", "github_markdown" => "GitHubMarkdown", "rdoc_folder" => "RDocFolder", "rdoc_options" => "RDocOptions", "rdoc_opt" => "RDocOpt", "rdoc_link" => "RDocLink", "rdoc_image" => "RDocImage", "rdoc_anchor" => "RDocAnchor", "rdoc_anchors" => "RDocAnchors", "rdoc_headings" => "RDocHeadings")
loader.setup

module RDoculous
end

# A file whose constant doesn't match its path fails here, not partway through a
# build.
loader.eager_load

# The order matters, and the last module prepended runs first: RootLinks leads a
# URL from the page, FileLinks notes the file it leads to, and only then does
# PageLinks send it to that file's page.
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::PageLinks)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::FileLinks)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::RawLinks)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::LinkNotes)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::UnnotedLookalikes)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::HeadingNotes)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::RootLinks)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::UnderTitle)
RDoc::Markup::ToHtmlCrossref.include(RDoculous::AnotherPage)
RDoc::TopLevel.include(RDoculous::Titled)
RDoc::TopLevel.include(RDoculous::PlainFile)
RDoc::TopLevel.prepend(RDoculous::ShortAddress)
RDoc::TopLevel.prepend(RDoculous::EscapedAddress)
RDoc::Markup::InlineParser.prepend(RDoculous::BracketedWords)
RDoc::Markup::PreProcess.prepend(RDoculous::IncludedFiles)
RDoc::Markup::Heading.singleton_class.prepend(RDoculous::LinklessHtml::Heading)
RDoc::Options.prepend(RDoculous::Placement)
RDoc::Options.prepend(RDoculous::RootedOptions)
RDoc::Options.prepend(RDoculous::FolderOfPages)
RDoc::Options.prepend(RDoculous::SiteOptions)
RDoc::RDoc.prepend(RDoculous::FlaglessOutput)
RDoc::RDoc.prepend(RDoculous::VersionRun)
RDoc::Store.prepend(RDoculous::PlacedStore)
RDoc::Store.prepend(RDoculous::NotedPages)
RDoc::Store.prepend(RDoculous::NamedPages)
RDoc::Store.prepend(RDoculous::LinkedFiles)
RDoc::Store.prepend(RDoculous::LeftOut)
RDoc::Parser.singleton_class.prepend(RDoculous::GitHubMarkdown::Choice)
RDoc::Parser.singleton_class.prepend(RDoculous::Listing::Choice)
RDoc::Parser.singleton_class.prepend(RDoculous::UnparseableFiles)
RDoc::Encoding.singleton_class.prepend(RDoculous::GitHubMarkdown::Reading)
