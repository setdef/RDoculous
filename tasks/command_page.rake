# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

desc "Write docs/reference/command.md from rdoculous.usage.kdl"
task :command_page do
  require_relative "command_page/command_page"
  File.write(CommandPage::FILE, CommandPage.text)
end
