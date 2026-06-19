# rbs_inline: enabled
# frozen_string_literal: true

require "fileutils"

module Moku6
  module Generators
    # Emits a sample Rails transactional outbox for audit events: a migration,
    # an ActiveRecord model, and a dispatcher (design section 13: Outbox sample).
    # The files are a starting point and are meant to be edited.
    class OutboxGenerator < BaseGenerator
      FILES = {
        "db/migrate/0001_create_audit_event_outbox.rb" => :migration,
        "app/models/audit_event_outbox.rb" => :model,
        "app/services/audit_event_dispatcher.rb" => :dispatcher
      }.freeze #: Hash[String, Symbol]

      #: (String dir) -> String
      def write(dir)
        FILES.each do |rel, kind|
          path = File.join(dir, rel)
          FileUtils.mkdir_p(File.dirname(path))
          File.write(path, send(kind))
        end
        dir
      end

      private

      def migration
        <<~RUBY
          # #{AUTOGEN_NOTE}
          class CreateAuditEventOutbox < ActiveRecord::Migration[7.1]
            def change
              create_table :audit_event_outbox do |t|
                t.string :event_id, null: false
                t.string :action, null: false
                t.jsonb :payload, null: false
                t.datetime :occurred_at, null: false
                t.datetime :dispatched_at
                t.timestamps
              end

              add_index :audit_event_outbox, :event_id, unique: true
              add_index :audit_event_outbox, :dispatched_at
            end
          end
        RUBY
      end

      def model
        <<~RUBY
          # frozen_string_literal: true
          # #{AUTOGEN_NOTE}
          class AuditEventOutbox < ApplicationRecord
            self.table_name = "audit_event_outbox"

            scope :pending, -> { where(dispatched_at: nil) }

            # Wire this as the AuditEvents sink:
            #   AuditEvents.sink = ->(event) { AuditEventOutbox.enqueue(event) }
            def self.enqueue(event)
              create!(
                event_id: event.fetch("event_id"),
                action: event.fetch("action"),
                payload: event,
                occurred_at: event.fetch("occurred_at")
              )
            end
          end
        RUBY
      end

      def dispatcher
        <<~RUBY
          # frozen_string_literal: true
          # #{AUTOGEN_NOTE}
          # Drains the outbox and forwards each event to a delivery backend
          # (HTTP endpoint, Pub/Sub, Kafka, BigQuery, ...). Run it periodically.
          class AuditEventDispatcher
            def initialize(delivery:)
              @delivery = delivery
            end

            def run(batch_size: 100)
              AuditEventOutbox.pending.order(:id).limit(batch_size).each do |record|
                @delivery.call(record.payload)
                record.update!(dispatched_at: Time.current)
              end
            end
          end
        RUBY
      end
    end
  end
end
