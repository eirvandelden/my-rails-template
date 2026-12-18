module Semver
  # Repo-specific: the files a release stamps and how.
  module Stamp
    VERSION_PATH = "VERSION"
    CHANGELOG_PATH = "CHANGELOG.md"
    PATHS = [ VERSION_PATH, CHANGELOG_PATH ].freeze
    CHECKS = [ %w[rake test] ].freeze

    #: (String) -> String
    def self.version_in(source)
      source[/\A(\d+\.\d+\.\d+)$/, 1].to_s
    end

    #: (String, Version) -> String
    def self.version_source(source, version)
      source.sub(/\A\d+\.\d+\.\d+/, version.to_s)
    end

    #: (String, Release) -> String
    def self.changelog_text(text, release)
      heading = release.notes[/\A## .*$/]
      raise ArgumentError, "#{heading} exists" if text.include?("#{heading}\n")

      first = text.index(/^## \d/) or raise ArgumentError, "no release heading in the changelog"
      text.dup.insert(first, "#{release.notes}\n")
    end
  end
end
