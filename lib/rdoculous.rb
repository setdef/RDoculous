# frozen_string_literal: true

require "rdoc"
require "zeitwerk"

loader = Zeitwerk::Loader.for_gem
loader.inflector.inflect("rdoculous" => "RDoculous", "github_markdown" => "GitHubMarkdown")
loader.setup

module RDoculous
end

# Zeitwerk loads every file now, as requires would, so a file whose constant
# doesn't match its path stops RDoculous before a build starts.
loader.eager_load

# Each change to an RDoc class is a module prepended to it. Of the modules
# prepended to one class, the method of the last one runs first.
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::MainPageLinks)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::VersionPage)
# FileLinks, prepended after SourceLinks, reads each URL before SourceLinks
# sends it to a page of the reference, which is no file of the version.
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::SourceLinks)
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::FileLinks)
# RawLinks notes each URL through FileLinks' note.
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::RawLinks)
# LinkNotes notes, in the store, the links and anchors of each page RDoc
# writes, for the link check. Where it stands in the order of the prepends
# doesn't matter: it reads only what the others return.
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::LinkNotes)
# RootLinks, prepended last, runs first: every other module reads a URL that
# leads from the page, as a browser reads it.
RDoc::Markup::ToHtmlCrossref.prepend(RDoculous::RootLinks)
RDoc::Markup::PreProcess.prepend(RDoculous::IncludedFiles)
RDoc::Markup::Heading.singleton_class.prepend(RDoculous::LinklessHtml::Heading)
RDoc::TopLevel.prepend(RDoculous::PlacedFile)
RDoc::Options.prepend(RDoculous::Placement)
RDoc::Store.prepend(RDoculous::PlacedStore)
RDoc::Store.prepend(RDoculous::NotedPages)
RDoc::Store.prepend(RDoculous::LinkedFiles)
RDoc::Store.prepend(RDoculous::LeftOutFiles)
RDoc::Parser.singleton_class.prepend(RDoculous::GitHubMarkdown::Choice)
RDoc::Parser.singleton_class.prepend(RDoculous::Listing::Choice)
RDoc::Parser.singleton_class.prepend(RDoculous::UnparseableFiles)
RDoc::Encoding.singleton_class.prepend(RDoculous::GitHubMarkdown::Reading)
