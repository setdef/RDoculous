# frozen_string_literal: true

require_relative "test_helper"

class StateFolderTest < Minitest::Test
  def test_is_the_state_folder_where_the_convention_has_one = assert_equal(
    xdg.state_dir.to_s,
    RDoculous::StateFolder.of(xdg)
  )

  def test_is_the_data_folder_where_the_convention_has_no_state_folder = assert_equal(
    windows.data_dir.to_s,
    RDoculous::StateFolder.of(windows)
  )

  def test_follows_the_convention_of_command_line_programs_on_this_computer = assert_equal(
    RDoculous::StateFolder.of(Etcetera.choose_app_strategy(RDoculous::StateFolder::APP)),
    RDoculous::StateFolder.of
  )

  def test_is_a_folder_of_rdoculous_s_alone = assert_equal "rdoculous", File.basename(RDoculous::StateFolder.of(xdg))

  def test_is_a_folder_of_setdef_s_where_the_convention_names_the_author = assert_match(
    %r{[/\\]setdef[/\\]RDoculous[/\\]data\z},
    RDoculous::StateFolder.of(windows)
  )

  private def xdg = Etcetera::AppStrategy::Xdg.new(RDoculous::StateFolder::APP)

  private def windows = Etcetera::AppStrategy::Windows.new(RDoculous::StateFolder::APP)
end
