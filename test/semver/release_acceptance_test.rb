require_relative "helper"

# The walking skeleton: two merged fragments end as one release on the remote, with a tag and a GitHub release.
class ReleaseAcceptanceTest < Minitest::Test
  include GitFixture

  def setup = setup_repository
  def teardown = teardown_repository

  def test_two_fragments_release_one_major_version
    merge("minor", name: "feature")
    merge("major", name: "break")
    repository.publish

    assert_equal "Release 2.0.0", origin_log.first
    assert_equal [ "2.0.0" ], origin_tags
    assert_includes sh(@origin, "git", "show", "main:CHANGELOG.md"), "## 2.0.0 - 2026-02-03"
    assert(@runner.gh_calls.any? { |call| call[1..3] == %w[release create 2.0.0] })
  end

  def test_a_minor_fragment_releases_3_1_0_with_its_notes
    write(Semver::Stamp::VERSION_PATH, "3.0.0\n")
    write("CHANGELOG.md", "# Changelog\n\n## 3.0.0 - 2026-01-01\n\n### Added\n- first\n")
    commit_all("at 3.0.0")
    merge("minor", name: "feature")
    repository.publish
    changelog = sh(@origin, "git", "show", "main:CHANGELOG.md")

    assert_equal "Release 3.1.0", origin_log.first
    assert_equal "3.1.0\n", sh(@origin, "git", "show", "main:VERSION")
    assert_operator changelog.index("## 3.1.0 - 2026-02-03"), :<, changelog.index("## 3.0.0")
    assert_equal [ "3.1.0" ], origin_tags
    assert_includes release_notes("3.1.0"), "## 3.1.0 - 2026-02-03"
  end

  private

  def release_notes(version)
    call = @runner.gh_calls.find { |command| command[1..3] == [ "release", "create", version ] }
    call[call.index("--notes") + 1]
  end
end
