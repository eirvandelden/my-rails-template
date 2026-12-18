require_relative "helper"

class VersionFileTest < Minitest::Test
  PATH = File.expand_path("../../VERSION", __dir__)

  def test_the_version_file_holds_one_plain_version_line
    assert_match(/\A\d+\.\d+\.\d+\n\z/, File.read(PATH))
  end

  def test_stamp_reads_the_version_from_the_file
    version = Semver::Stamp.version_in(File.read(PATH))

    assert_equal File.read(PATH).strip, version
  end
end
