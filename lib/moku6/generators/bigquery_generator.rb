# rbs_inline: enabled
# frozen_string_literal: true

module Moku6
  module Generators
    # Emits BigQuery DDL for the shared envelope (design section 12.5).
    # Fields live in the `metadata JSON` column, consistent with section 8.
    class BigQueryGenerator < BaseGenerator
      #: () -> String
      def render
        <<~SQL
          -- #{AUTOGEN_NOTE}
          CREATE TABLE audit_events (
            event_id    STRING    NOT NULL,
            action      STRING    NOT NULL,
            occurred_at TIMESTAMP NOT NULL,
            actor       JSON,
            target      JSON,
            metadata    JSON,
            privacy     JSON,
            created_at  TIMESTAMP NOT NULL
          )
          PARTITION BY DATE(occurred_at)
          CLUSTER BY action;
        SQL
      end
    end
  end
end
