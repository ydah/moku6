# rbs_inline: enabled
# frozen_string_literal: true

require "yaml"
require "json"

require_relative "moku6/version"

module Moku6
  class Error < StandardError; end

  class UsageError < Error; end # mapped to exit code 2
end

require_relative "moku6/config"
require_relative "moku6/event"
require_relative "moku6/catalog"
require_relative "moku6/loader"
require_relative "moku6/offense"
require_relative "moku6/result"
require_relative "moku6/reporter"
require_relative "moku6/envelope_schema"

# rules
require_relative "moku6/rules/base_rule"
require_relative "moku6/rules/schema_rule"
require_relative "moku6/rules/action_naming_rule"
require_relative "moku6/rules/label_description_rule"
require_relative "moku6/rules/uniqueness_rule"
require_relative "moku6/rules/privacy_masking_rule"
require_relative "moku6/rules/visibility_rule"
require_relative "moku6/rules/retention_rule"
require_relative "moku6/rules/example_consistency_rule"
require_relative "moku6/rules/pii_field_name_heuristic_rule"
require_relative "moku6/linter"
require_relative "moku6/differ"

# generators
require_relative "moku6/generators/base_generator"
require_relative "moku6/generators/docs_generator"
require_relative "moku6/generators/json_schema_generator"
require_relative "moku6/generators/typescript_generator"
require_relative "moku6/generators/ruby_generator"
require_relative "moku6/generators/bigquery_generator"
require_relative "moku6/generators/cloud_events_generator"
require_relative "moku6/generators/event_catalog_generator"
require_relative "moku6/generators/open_api_generator"
require_relative "moku6/generators/rails_generator"
require_relative "moku6/generators/outbox_generator"
require_relative "moku6/generators/example_generator"
require_relative "moku6/generators"

require_relative "moku6/initializer"
require_relative "moku6/generate"
require_relative "moku6/cli"
