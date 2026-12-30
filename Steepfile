# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "tasks/project_files"

# The target lists each file, since a folder would take in those that git
# ignores. Restart Steep after you add one.
target :lib do
  signature(*ProjectFiles.matching("sig/**/*.rbs"))
  check(*ProjectFiles.matching("lib/**/*.rb"), "exe/rdoculous")

  library "cgi-escape", "delegate", "erb", "etc", "ferro-kdl", "ferro-usage_lib", "fileutils", "json", "open3", "pathname", "prism", "psych", "strscan", "tmpdir", "uri"

  # Steep reports a crash inside a file (UnexpectedError) as a hint, a file
  # it can't parse (SyntaxError) as information, and syntax it doesn't type
  # (UnsupportedSyntax), such as case/in or an anonymous * passed on, as a
  # hint: all below warning, the lowest severity that steep check fails on.
  # It checks nothing more of code it crashed on or couldn't parse, and
  # nothing inside a case/in. steep check fails on all three as errors, so
  # that no such code passes unchecked.
  configure_code_diagnostics(Steep::Diagnostic::Ruby::UnexpectedError => :error, Steep::Diagnostic::Ruby::SyntaxError => :error, Steep::Diagnostic::Ruby::UnsupportedSyntax => :error)

  # Steep reports a constant or a variable that holds a value of another type
  # than its signature declares (IncompatibleAssignment) as a hint, so such a
  # constant passed. steep check fails on it as an error.
  configure_code_diagnostics(Steep::Diagnostic::Ruby::IncompatibleAssignment => :error)
end
