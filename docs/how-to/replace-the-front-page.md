<!--
SPDX-FileCopyrightText: 2026 setdef
SPDX-License-Identifier: CC-BY-SA-4.0
-->

# How to replace the front page

The front page is the `index.html` at the root of your site. RDoculous writes a plain list of versions there. To have your website's header, a word of welcome, or a different list, write the page yourself as an [ERB](https://docs.ruby-lang.org/en/master/ERB.html) template.

You may not need one:

- **To send readers straight to the docs,** use [`root "latest"`](../reference/settings.md#root). The site then has no front page.
- **To change only the colors,** [use a style sheet](match-your-website.md#add-a-style-sheet).

## Write the template

1. Save this in your project as `docs/.front-page.html.erb`, a path from [the project's root](../reference/settings.md#the-projects-root). A name that starts with a dot tells people that it isn't one of your docs.

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```erb
   <!DOCTYPE html>
   <html lang="en">
   <head>
   <meta charset="UTF-8">
   <meta name="viewport" content="width=device-width, initial-scale=1">
   <title><%= ERB::Util.h(name) %> documentation</title>
   <%- scheme_scripts.each do |script| -%>
   <script src="<%= ERB::Util.h(script) %>"></script>
   <%- end -%>
   <%- style_sheets.each do |style_sheet| -%>
   <link rel="stylesheet" href="<%= ERB::Util.h(style_sheet) %>">
   <%- end -%>
   </head>
   <body class="rdoculous-front-page">
   <main>
   <h1><%= ERB::Util.h(name) %></h1>
   <%- latest = versions.find(&:latest) -%>
   <p><a href="<%= ERB::Util.h(latest.href) %>">Read the docs for <%= ERB::Util.h(latest.name) %></a></p>
   <h2>Other versions</h2>
   <ul>
   <%- versions.reject(&:latest).each do |version| -%>
   <li><a href="<%= ERB::Util.h(version.href) %>"><%= ERB::Util.h(version.name) %></a></li>
   <%- end -%>
   </ul>
   </main>
   </body>
   </html>
   ```
   <!-- SPDX-SnippetEnd -->

2. Name it in `.config/rdoculous/config.kdl`:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```kdl
   version-index "docs/.front-page.html.erb"
   ```
   <!-- SPDX-SnippetEnd -->

3. Commit both files, and build:

   <!--
   SPDX-SnippetBegin
   SPDX-License-Identifier: MIT-0
   SPDX-SnippetCopyrightText: 2026 setdef
   -->
   ```sh
   rdoculous build
   ```
   <!-- SPDX-SnippetEnd -->

4. Open `tmp/site/index.html`.

RDoculous uses the template as it is in your last commit, so commit each change before you build.

## Make it yours

Everything outside `<%` and `%>` is HTML, so put your website's header and footer where you want them. A few things to know:

- **[Paths start from the root of the docs site](../reference/front-page-template.md#variables).** To link to your website, write the whole address.
- **Images** need a whole address too. RDoculous doesn't copy a file that only the template shows.
- **To drop the theme's look,** take out the loops over `scheme_scripts` and `style_sheets`, and link your website's style sheet.
- **[Escape what you write from a variable](../reference/front-page-template.md#rules),** with `ERB::Util.h`, as here. ERB doesn't do it for you.

[The front page template](../reference/front-page-template.md) has every variable, what each version can tell you, and how to add the "Copy as Markdown" action.

## When the build stops

An error in the template stops the build, with the line it's on:

<!--
SPDX-SnippetBegin
SPDX-License-Identifier: MIT-0
SPDX-SnippetCopyrightText: 2026 setdef
-->
```text
rdoculous: docs/.front-page.html.erb:16: undefined local variable or method 'lastest' for main
```
<!-- SPDX-SnippetEnd -->
