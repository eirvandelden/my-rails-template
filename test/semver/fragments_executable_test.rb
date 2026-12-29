require_relative "helper"
require "open3"
require "rbconfig"

class FragmentsExecutableTest < Minitest::Test
  include GitFixture

  EXECUTABLE = File.expand_path("../../script/semver/fragments", __dir__)

  def setup = setup_repository
  def teardown = teardown_repository

  def test_exits_zero_and_counts_valid_fragments
    fragment("minor")
    commit_all("add a fragment")
    output, status = run_fragments

    assert_predicate status, :success?
    assert_includes output, "1 changelog fragments are valid"
  end

  def test_exits_one_on_an_unknown_level
    write("changelog.d/huge.md", "---\nlevel: huge\n---\n### Added\n- x\n")
    commit_all("add a bad fragment")
    output, status = run_fragments

    refute_predicate status, :success?
    assert_includes output, "huge"
  end

  def test_passes_with_no_fragments
    output, status = run_fragments

    assert_predicate status, :success?
    assert_includes output, "0 changelog fragments are valid"
  end

  private

  def run_fragments
    Open3.capture2e(RbConfig.ruby, EXECUTABLE, chdir: @work)
  end
end
