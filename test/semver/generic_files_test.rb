require_relative "helper"

# The generic files are copied from mvpa.css, so they must stay free of this repository's names.
class GenericFilesTest < Minitest::Test
  GENERIC = %w[level version fragment release repository shell semver].freeze

  def test_generic_files_name_no_repository_paths
    GENERIC.each do |name|
      source = File.read(File.expand_path("../../script/semver/#{name}.rb", __dir__))

      %w[template rails config.x "VERSION"].each do |word|
        refute_includes source, word, "#{name}.rb names #{word}"
      end
    end
  end
end
