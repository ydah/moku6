# frozen_string_literal: true

require_relative "lib/moku6/version"

Gem::Specification.new do |spec|
  spec.name = "moku6"
  spec.version = Moku6::VERSION
  spec.authors = ["Yudai Takada"]
  spec.email = ["t.yudai92@gmail.com"]

  spec.summary = "Define, lint, and document business-level audit events."
  spec.description = "moku6 is not another audit log storage library. " \
                     "It helps teams define what should be recorded as audit events, " \
                     "how each event should be shaped, which fields are required, " \
                     "whether personal data must be hidden, and whether the event can be shown to customers."
  spec.homepage = "https://github.com/ydah/moku6"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 3.1.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.files = Dir.chdir(__dir__) do
    Dir["lib/**/*", "exe/*", "schemas/**/*", "sig/**/*",
      "README.md", "LICENSE.txt"] +
      Dir.glob("templates/**/*", File::FNM_DOTMATCH).reject { |f| File.directory?(f) }
  end
  spec.bindir = "exe"
  spec.executables = ["moku6"]
  spec.require_paths = ["lib"]

  spec.add_dependency "senko", "~> 0.1"
end
