# frozen_string_literal: true

require "tmpdir"
require "json"
require "yaml"

RSpec.describe "future generators" do
  let(:config) { Moku6::Config.load({}) }
  let(:catalog) { Moku6::Loader.new("spec/fixtures/catalog_valid").load }

  describe Moku6::Generators::CloudEventsGenerator do
    it "emits a CloudEvents schema per action" do
      Dir.mktmpdir do |dir|
        described_class.new(catalog, config).write(dir)
        schema = JSON.parse(File.read(File.join(dir, "employee.updated.json")))
        expect(schema.dig("properties", "type", "const")).to eq("employee.updated")
        expect(schema.dig("properties", "specversion", "const")).to eq("1.0")
        expect(schema.dig("properties", "data", "required")).to include("employee_id")
      end
    end
  end

  describe Moku6::Generators::EventCatalogGenerator do
    it "emits an EventCatalog document per action" do
      Dir.mktmpdir do |dir|
        described_class.new(catalog, config).write(dir)
        md = File.read(File.join(dir, "employee.updated", "index.md"))
        expect(md).to include("id: employee.updated")
        expect(md).to include("name: Employee updated")
        expect(md).to include("version: #{Moku6::VERSION}")
        expect(md).to include("| employee_id | string | Yes |")
      end
    end
  end

  describe Moku6::Generators::OpenApiGenerator do
    it "emits a valid OpenAPI 3.1 document" do
      yaml = described_class.new(catalog, config).render
      doc = YAML.safe_load(yaml)
      expect(doc["openapi"]).to eq("3.1.0")
      expect(doc["webhooks"]).to have_key("employee.updated")
      expect(doc.dig("components", "schemas", "employee.updated", "properties", "action", "const"))
        .to eq("employee.updated")
    end
  end

  describe Moku6::Generators::RailsGenerator do
    it "emits a compilable emitter SDK" do
      rb = described_class.new(catalog, config).render
      expect(rb).to include("module AuditEvents")
      expect(rb).to include("def employee_updated(actor:, target:, employee_id:, changed_fields:, occurred_at: Time.now.utc)")
      expect { RubyVM::InstructionSequence.compile(rb) }.not_to raise_error
    end
  end

  describe Moku6::Generators::OutboxGenerator do
    it "emits compilable outbox files" do
      Dir.mktmpdir do |dir|
        described_class.new(catalog, config).write(dir)
        %w[
          db/migrate/0001_create_audit_event_outbox.rb
          app/models/audit_event_outbox.rb
          app/services/audit_event_dispatcher.rb
        ].each do |rel|
          src = File.read(File.join(dir, rel))
          expect { RubyVM::InstructionSequence.compile(src) }.not_to raise_error
        end
      end
    end
  end
end
