# frozen_string_literal: true

target :lib do
  signature "sig"

  check "lib"
  # Thor subcommands are not part of the typed surface.
  ignore "lib/moku6/cli.rb"
  ignore "lib/moku6/generate.rb"
  # Struct definition; typed via sig/manual/offense.rbs.
  ignore "lib/moku6/offense.rb"

  library "json", "yaml", "fileutils"

  configure_code_diagnostics do |hash|
    # Empty literals flowing into typed APIs are pervasive here and harmless.
    hash[Steep::Diagnostic::Ruby::UnannotatedEmptyCollection] = nil
  end
end
