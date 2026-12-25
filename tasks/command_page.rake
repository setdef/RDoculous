# frozen_string_literal: true

desc "Write docs/reference/command.md from rdoculous.usage.kdl"
task :command_page do
  require_relative "command_page/command_page"
  File.write(CommandPage::FILE, CommandPage.text)
end
