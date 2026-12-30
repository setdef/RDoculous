# frozen_string_literal: true

# SPDX-FileCopyrightText: 2026 setdef
# SPDX-License-Identifier: AGPL-3.0-or-later

require_relative "test_helper"

class SchemaTest < Minitest::Test
  def test_passes_settings_that_match_it = assert_empty faults(%(name "Shop"\ncheck-links #true\n))

  def test_reads_a_node_that_refers_to_another_as_that_one
    schema = RDoculous::Schema.parse(%(document {\n  node exclude id=exclude {\n    value {\n      min 1\n      type string\n    }\n  }\n  node gems {\n    children {\n      node ref=#"[id="exclude"]"#\n    }\n  }\n}\n))
    faults = schema.faults(Ferro::Kdl::KdlDocument.parse(%(gems {\n  exclude "docs"\n  exclude 7\n  hide "docs"\n}\n)))

    assert_equal ["exclude takes a string, not 7", "gems has no setting named hide"], faults.map(&:message)
  end

  def test_passes_in_the_block_of_gems_what_a_gem_s_file_can_have = assert_empty faults(%(gem-index "a.erb"\ngems "gems/*" "libs/*" {\n  tags "v*"\n  versions "major"\n  section "Guides" path="docs/**" {\n    group path="*/pay*"\n  }\n  exclude "a"\n  exclude "b"\n  theme "folio"\n}\n))

  def test_finds_in_the_block_of_gems_what_is_about_the_set = assert_equal(
    ["2: gems has no setting named name", "3: gems has no setting named gem-index", "4: gems has no setting named canonical-root", "5: gems has no setting named gems"],
    faults(%(gems "gems/*" {\n  name "Shop"\n  gem-index "a.erb"\n  canonical-root "https://example.com/"\n  gems "x"\n}\n))
  )

  def test_finds_a_wrong_value_in_the_block_of_gems = assert_equal ["2: versions takes major or minor or patch or latest-and-trunk or trunk or latest, not \"all\""], faults(%(gems "gems/*" {\n  versions "all"\n}\n))

  def test_finds_gems_without_a_pattern_and_gems_twice = assert_equal ["1: gems takes at least 1 argument", "2: gems is given 2 times, and RDoculous takes at most 1"], faults(%(gems\ngems "gems/*"\n))

  def test_passes_a_style_sheet = assert_empty faults(%(style-sheet "doc/custom.css"\n))

  def test_finds_a_style_sheet_of_the_wrong_type = assert_equal ["1: style-sheet takes a string, not #true"], faults("style-sheet #true\n")

  def test_finds_a_style_sheet_given_twice = assert_equal ["2: style-sheet is given 2 times, and RDoculous takes at most 1"], faults(%(style-sheet "a.css"\nstyle-sheet "b.css"\n))

  def test_passes_a_main_page = assert_empty faults(%(main-page "profile/README.md"\n))

  def test_finds_a_main_page_of_the_wrong_type = assert_equal ["1: main-page takes a string, not 7"], faults("main-page 7\n")

  def test_finds_a_main_page_given_twice = assert_equal ["2: main-page is given 2 times, and RDoculous takes at most 1"], faults(%(main-page "a.md"\nmain-page "b.md"\n))

  def test_passes_calls_at_the_top_and_inside_a_section = assert_empty faults(%(call "**/README.md" "Start Here"\ncall (regex)#"_$"# ""\nsection "Guides" path="docs/**" {\n  call "reference" "Detailed Info"\n}\n))

  def test_finds_a_call_without_its_anchor_text = assert_equal ["1: call takes at least 2 arguments"], faults(%(call "docs/reference"\n))

  def test_finds_a_call_with_too_many_arguments = assert_equal ["1: call takes at most 2 arguments"], faults(%(call "a" "b" "c"\n))

  def test_passes_a_files_mode_section_of_examples_with_groups = assert_empty faults(%(section "Guides" path="doc/**"\nsection "Examples" path="examples/**" mode="files" with-files="rb" {\n  group "Apps" path="app_*"\n  group "Widgets" path="widget_*"\n}\nhide "examples/verify_*"\n))

  def test_finds_an_examples_setting = assert_equal ["1: RDoculous has no setting named examples"], faults(%(examples {\n  group "app_*"\n}\n))

  def test_passes_exclude_settings_with_any_number_of_patterns = assert_empty faults(%(exclude "AGENTS.md"\nexclude "CLAUDE.md" "docs/drafts/**" "SECURITY.md"\n))

  def test_finds_an_exclude_without_a_pattern = assert_equal ["1: exclude takes at least 1 argument"], faults("exclude\n")

  def test_finds_an_exclude_pattern_of_the_wrong_type = assert_equal ["1: exclude takes a string, not #true"], faults(%(exclude "AGENTS.md" #true\n))

  def test_passes_hide_settings_with_any_number_of_patterns = assert_empty faults(%(hide "AGENTS.md" "CLAUDE.md" "docs/archived/**"\nhide "examples/verify_*"\n))

  def test_finds_a_hide_with_searchable = assert_equal ["1: hide can't have a property"], faults(%(hide "examples/verify_*" searchable=#true\n))

  def test_finds_a_hide_without_a_pattern = assert_equal ["1: hide takes at least 1 argument"], faults("hide\n")

  def test_passes_sections_with_and_without_a_title_or_a_path = assert_empty faults(%(section "For Contributors" path="docs/contributors/**"\nsection path="docs/tutorials/**"\nsection "Learn More"\nsection\n))

  def test_passes_groups_with_and_without_a_title_and_with_calls = assert_empty faults(%(section path="demos/**" {\n  group "Applications" path="app_*"\n  group path="widgets/**" {\n    call "widgets/barchart" "Bar Charts"\n  }\n}\n))

  def test_passes_with_files_on_a_section_with_and_without_a_path = assert_empty faults(%(section path="demos/**" with-files="rb,js"
section "Learn More" with-files="rb"
))

  def test_finds_with_files_of_the_wrong_type = assert_equal ["1: with-files takes a string, not #true"], faults(%(section path="demos/**" with-files=#true
))

  def test_passes_a_section_s_reference = assert_empty faults(%(section path="examples/**" reference=#false\nsection "Learn More" reference=#true\n))

  def test_finds_a_reference_of_the_wrong_type = assert_equal ['1: reference takes a boolean, not "no"'], faults(%(section path="examples/**" reference="no"\n))

  def test_passes_a_section_s_mode = assert_empty faults(%(section path="examples/**" mode="files"\nsection path="docs/**" mode="pages"\nsection "Learn More" mode="files"\n))

  def test_finds_a_mode_it_doesn_t_list = assert_equal ['1: mode takes pages or files, not "file"'], faults(%(section path="examples/**" mode="file"\n))

  def test_finds_a_mode_on_a_group = assert_equal ["2: group has no property named mode"], faults(%(section path="examples/**" {\n  group path="app_*" mode="files"\n}\n))

  def test_finds_a_group_without_a_path = assert_equal ["2: group needs a property named path"], faults(%(section path="demos/**" {\n  group "Applications"\n}\n))

  def test_finds_a_group_with_two_titles = assert_equal ["2: group takes at most 1 argument"], faults(%(section {\n  group "Apps" "More" path="demos/app_*"\n}\n))

  def test_finds_a_group_inside_a_group = assert_equal ["3: group has no setting named group"], faults(%(section {\n  group path="demos/**" {\n    group path="demos/app_*"\n  }\n}\n))

  def test_finds_a_group_at_the_top = assert_equal ["1: RDoculous has no setting named group"], faults(%(group path="demos/**"\n))

  def test_finds_a_section_with_two_titles = assert_equal ["1: section takes at most 1 argument"], faults(%(section "Guides" "More" path="docs/**"\n))

  def test_finds_a_section_path_of_the_wrong_type = assert_equal ["1: path takes a string, not #true"], faults(%(section "Guides" path=#true\n))

  def test_passes_each_root_it_lists = assert_empty [*faults(%(root index\n)), *faults(%(root trunk\n)), *faults(%(root latest\n))]

  def test_finds_a_root_it_doesn_t_list = assert_equal ["1: root takes index or trunk or latest, not releases"], faults(%(root releases\n))

  def test_finds_a_root_given_twice = assert_equal ["2: root is given 2 times, and RDoculous takes at most 1"], faults(%(root index\nroot trunk\n))

  def test_passes_each_theme_it_lists = assert_empty [*faults(%(theme aliki\n)), *faults(%(theme folio\n)), *faults(%(theme kumiko\n))]

  def test_finds_a_theme_it_doesn_t_list = assert_equal ["1: theme takes aliki or folio or kumiko, not darkfish"], faults(%(theme darkfish\n))

  def test_passes_an_oldest_version = assert_empty faults(%(oldest-version "1.0.0"\n))

  def test_finds_an_oldest_version_of_the_wrong_type = assert_equal ["1: oldest-version takes a string, not 1"], faults(%(oldest-version 1\n))

  def test_finds_an_oldest_version_given_twice = assert_equal ["2: oldest-version is given 2 times, and RDoculous takes at most 1"], faults(%(oldest-version "1.0.0"\noldest-version "2.0.0"\n))

  def test_passes_each_versions_it_lists = assert_empty %w[major minor patch latest-and-trunk trunk latest].flat_map { faults(%(versions #{it}\n)) }

  def test_finds_a_versions_it_doesn_t_list = assert_equal ["1: versions takes major or minor or patch or latest-and-trunk or trunk or latest, not all"], faults(%(versions all\n))

  def test_finds_a_versions_given_twice = assert_equal ["2: versions is given 2 times, and RDoculous takes at most 1"], faults(%(versions major\nversions minor\n))

  def test_passes_no_settings = assert_empty faults("")

  def test_finds_a_setting_it_doesn_t_name = assert_equal ["2: RDoculous has no setting named colour"], faults(%(name "Shop"\ncolour red\n))

  def test_finds_a_setting_given_more_often_than_it_allows = assert_equal ["2: name is given 3 times, and RDoculous takes at most 1"], faults(%(name a\nname b\nname c\n))

  def test_finds_a_value_of_the_wrong_type = assert_equal ["1: check-links takes a boolean, not \"yes\""], faults(%(check-links "yes"\n))

  def test_finds_a_setting_with_too_few_values = assert_equal ["1: check-links takes at least 1 argument"], faults("check-links\n")

  def test_finds_a_setting_with_too_many_values = assert_equal ["1: name takes at most 1 argument"], faults(%(name a b c\n))

  def test_finds_the_first_argument_past_the_most_a_value_takes = assert_equal ["2: name takes at most 1 argument"], faults(%(name a \\\n  b \\\n  c\n))

  def test_reads_the_first_of_a_rule_given_twice = assert_equal ["2: pair is given 3 times, and RDoculous takes at most 1"], faults(%(pair\npair\npair\n), schema: RDoculous::Schema.parse("document {\n    node pair {\n        max 1\n        max 3\n    }\n}\n"))

  def test_counts_arguments_in_the_plural = assert_equal ["1: pair takes at least 2 arguments", "2: pair takes at most 2 arguments"], faults(%(pair a\npair a b c\n), schema: PAIR)

  def test_gives_the_least_and_the_most_a_value_takes_when_they_differ = assert_equal ["1: range takes at least 1 argument", "2: range takes at most 3 arguments"], faults(%(range\nrange a b c d\n), schema: RANGE)

  def test_passes_any_number_of_arguments_past_the_least_when_a_value_has_no_most = assert_empty faults(%(tags a b c d e\n), schema: TAGS)

  def test_finds_too_few_arguments_when_a_value_has_no_most = assert_equal ["1: tags takes at least 1 argument"], faults("tags\n", schema: TAGS)

  def test_lists_faults_in_the_order_of_their_lines_when_a_setting_comes_again_after_another = assert_equal(
    ["1: RDoculous has no setting named a", "2: RDoculous has no setting named b", "3: RDoculous has no setting named a"],
    faults(%(a\nb\na\n))
  )

  def test_finds_every_setting_unnamed_when_the_schema_names_none = assert_equal ["1: RDoculous has no setting named a"], faults("a\n", schema: RDoculous::Schema.parse("document {\n}\n"))

  def test_finds_a_property = assert_equal ["1: name can't have a property"], faults(%(name a lang=en\n))

  def test_finds_child_nodes = assert_equal ["2: name can't have child nodes"], faults(%(// A comment\nname a {\n  more b\n}\n))

  def test_lists_faults_in_the_order_of_their_lines = assert_equal(
    ["1: RDoculous has no setting named a", "2: name takes a string, not 1", "3: RDoculous has no setting named b"],
    faults(%(a\nname 1\nb\n))
  )

  def test_passes_a_node_with_the_properties_and_child_nodes_it_allows = assert_empty faults(%(shelf sorted=#true {\n  book "a"\n  book "b"\n  book "c"\n}\n), schema: SHELF)

  def test_passes_a_node_without_its_properties_and_child_nodes = assert_empty faults("shelf\n", schema: SHELF)

  def test_finds_a_property_of_the_wrong_type = assert_equal ["1: sorted takes a boolean, not 7", "2: sorted takes a boolean, not \"yes\""], faults(%(shelf sorted=7\nshelf sorted="yes"\n), schema: SHELVES)

  def test_finds_a_property_the_node_doesn_t_name = assert_equal ["1: shelf has no property named colour"], faults(%(shelf colour=red\n), schema: SHELF)

  def test_passes_a_node_with_a_property_it_requires = assert_empty faults(%(label text="Fiction"\n), schema: LABEL)

  def test_finds_a_node_without_a_property_it_requires = assert_equal ["2: label needs a property named text"], faults(%(label text="Fiction"\nlabel\n), schema: LABEL)

  def test_finds_a_missing_property_beside_one_it_has = assert_equal ["1: label needs a property named text"], faults(%(label color="red"\n), schema: LABEL)

  def test_finds_a_missing_property_only_where_the_schema_requires_it = assert_empty faults(%(label text="Fiction"\n), schema: RDoculous::Schema.parse("document {\n    node label {\n        prop text {\n            required #false\n            type string\n        }\n        prop color {\n            required #false\n            type string\n        }\n    }\n}\n"))

  def test_finds_an_argument_of_a_node_that_takes_none = assert_equal ["1: shelf can't have an argument"], faults(%(shelf "top"\n), schema: SHELF)

  def test_finds_a_child_node_it_doesn_t_name_by_its_parent = assert_equal ["2: shelf has no setting named pen"], faults(%(shelf {\n  pen "a"\n}\n), schema: SHELF)

  def test_finds_the_faults_of_a_child_node = assert_equal ["2: book takes a string, not 7", "3: book can't have a property"], faults(%(shelf {\n  book 7\n  book "a" lang=en\n}\n), schema: SHELF)

  def test_finds_child_nodes_of_a_child_node = assert_equal ["2: book can't have child nodes"], faults(%(shelf {\n  book "a" {\n    page 1\n  }\n}\n), schema: SHELF)

  def test_passes_a_property_its_enum_lists = assert_empty faults(%(shelf order="author"\n), schema: SORTED)

  def test_finds_a_property_its_enum_doesn_t_list = assert_equal ['1: order takes title or author or year, not "color"'], faults(%(shelf order="color"\n), schema: SORTED)

  def test_finds_a_property_of_the_wrong_type_once_whatever_its_enum = assert_equal ["1: order takes a string, not 7"], faults(%(shelf order=7\n), schema: SORTED)

  def test_passes_an_argument_its_enum_lists = assert_empty faults(%(order author\n), schema: ORDER)

  def test_finds_an_argument_its_enum_doesn_t_list = assert_equal ['1: order takes title or author, not "color"'], faults(%(order "color"\n), schema: ORDER)

  def test_finds_an_argument_of_the_wrong_type_once_whatever_its_enum = assert_equal ["1: order takes a string, not 7"], faults(%(order 7\n), schema: ORDER)

  def test_counts_a_node_in_a_child_block = assert_equal ["3: cover is given 2 times, and RDoculous takes at most 1"], faults(%(shelf {\n  cover "a"\n  cover "b"\n}\n), schema: SHELF)

  PAIR = RDoculous::Schema.parse(<<~KDL)
    document {
        node pair {
            max 2
            value {
                min 2
                max 2
                type string
            }
        }
    }
  KDL

  RANGE = RDoculous::Schema.parse(<<~KDL)
    document {
        node range {
            max 2
            value {
                min 1
                max 3
                type string
            }
        }
    }
  KDL

  TAGS = RDoculous::Schema.parse(<<~KDL)
    document {
        node tags {
            value {
                min 1
                type string
            }
        }
    }
  KDL

  SHELF = RDoculous::Schema.parse(<<~KDL)
    document {
        node shelf {
            max 1
            prop sorted {
                type boolean
            }
            children {
                node book {
                    value {
                        min 1
                        max 1
                        type string
                    }
                }
                node cover {
                    max 1
                    value {
                        min 1
                        max 1
                        type string
                    }
                }
            }
        }
    }
  KDL

  LABEL = RDoculous::Schema.parse(<<~KDL)
    document {
        node label {
            prop text {
                required #true
                type string
            }
            prop color {
                type string
            }
        }
    }
  KDL

  SORTED = RDoculous::Schema.parse(<<~KDL)
    document {
        node shelf {
            prop order {
                type string
                enum title author year
            }
        }
    }
  KDL

  ORDER = RDoculous::Schema.parse(<<~KDL)
    document {
        node order {
            value {
                min 1
                max 1
                type string
                enum title author
            }
        }
    }
  KDL

  SHELVES = RDoculous::Schema.parse(<<~KDL)
    document {
        node shelf {
            prop sorted {
                type boolean
            }
        }
    }
  KDL

  private def faults(text, schema: RDoculous::Schema::SETTINGS) = schema.faults(Ferro::Kdl::KdlDocument.parse(text)).map { it.report("x", text).delete_prefix("x:") }
end
