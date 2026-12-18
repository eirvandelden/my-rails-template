require "minitest/autorun"
require "tmpdir"

# A release that makes apps act carries numbered Upgrading steps and is a major version.
class ChangelogUpgradingTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  RETROACTIVE = { "3.0.0" => "2026-12-08", "2.0.0" => "2026-11-06", "1.0.0" => "2026-07-21" }.freeze
  UPGRADING_LINK = %r{\]\((?:\./)?UPGRADING\.md|^\s*\[[^\]]+\]:\s*(?:\./)?UPGRADING\.md}
  UPGRADING_LINK = %r{\]\((?:\./)?UPGRADING\.md|^\s*\[[^\]]+\]:\s*(?:\./)?UPGRADING\.md}

  def test_every_heading_holds_a_version_and_a_date
    headings.each { |heading| assert_match(/\A## \d+\.\d+\.\d+ - \d{4}-\d{2}-\d{2}\z/, heading) }
  end

  def test_the_retroactive_sections_are_present
    RETROACTIVE.each do |version, date|
      assert_includes headings, "## #{version} - #{date}"
    end
  end

  def test_each_entry_holds_exactly_one_release_heading
    sections.each { |section| assert_equal 1, section.scan(/^## /).size }
  end

  def test_an_entry_with_upgrading_steps_is_a_major_version
    sections.each do |section|
      next unless section.include?("### Upgrading")

      assert_match(/\A## \d+\.0\.0 /, section, "an entry with Upgrading is a major release")
    end
  end

  def test_the_header_holds_no_release_heading_line
    header = File.read(changelog)[/\A.*?(?=^## \d|\z)/m]

    refute_match(/^## \d/, header)
    assert_operator header.size, :<, File.read(changelog).size
  end

  def test_retroactive_upgrading_sections_use_the_step_format
    sections.each do |section|
      upgrading = section[/^### Upgrading\n(.*?)(?=^### |^## |\z)/m, 1] or next

      assert_match(/\A1\. /, upgrading)
      lines = upgrading.lines(chomp: true).reject { |line| line.strip.empty? }
      lines.each { |line| assert_match(/\A(\d+\. | {2,}\S)/, line, "not a step or continuation: #{line}") }
    end
  end

  def test_retroactive_sections_name_commits_on_main
    text = File.read(changelog)

    assert_includes text, "git show 7883628"
    %w[5d4f16c 71d332e 1ef40f9 31e6664 ee8e7e0].each { |sha| refute_includes text, sha }
  end

  def test_a_relative_or_reference_link_counts_as_a_link_to_upgrading
    Dir.mktmpdir do |dir|
      File.write(File.join(dir, "inline.md"), "See [x](./UPGRADING.md#top).\n")
      File.write(File.join(dir, "reference.md"), "[x]: UPGRADING.md\n")
      File.write(File.join(dir, "mention.md"), "UPGRADING.md is gone.\n")

      assert_equal %w[inline.md reference.md], files_linking_to_upgrading(dir).sort
    end
  end

  def test_no_file_links_to_upgrading
    assert_empty files_linking_to_upgrading(ROOT)
  end

  private

  def files_linking_to_upgrading(root)
    Dir.glob("**/*", File::FNM_DOTMATCH, base: root).select { |path| linked?(root, path) }
  end

  def linked?(root, path)
    return false if path.start_with?(".git/", ".worktrees/", "docs/changes/") || path == "test/changelog_upgrading_test.rb"

    full = File.join(root, path)
    File.file?(full) && File.read(full, encoding: "UTF-8").match?(UPGRADING_LINK)
  rescue ArgumentError
    false
  end

  def sections
    File.read(changelog).split(/^(?=## \d)/).drop(1)
  end

  def headings
    File.read(changelog).scan(/^## .*$/)
  end

  def changelog
    ENV.fetch("TEMPLATE_CHANGELOG") { File.join(ROOT, "CHANGELOG.md") }
  end
end
