# frozen_string_literal: true

module Moku6
  # keyword_init is required on Ruby 3.1 (required_ruby_version >= 3.1.0).
  Offense = Struct.new(
    :rule,      # String  rule id
    :severity,  # Symbol  :error | :warning
    :action,    # String  target action (nil if unknown)
    :file,      # String  source file path
    :message,   # String  human-readable message
    keyword_init: true # standard:disable Style/RedundantStructKeywordInit
  )
end
