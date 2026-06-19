# frozen_string_literal: true

require "tmpdir"
require "json"

RSpec.describe Moku6::Generators::JsonSchemaGenerator do
  let(:config) { Moku6::Config.load({}) }
  let(:catalog) { Moku6::Loader.new("spec/fixtures/catalog_valid").load }

  it "emits an envelope schema per action" do
    Dir.mktmpdir do |dir|
      described_class.new(catalog, config).write(dir)
      schema = JSON.parse(File.read(File.join(dir, "employee.updated.json")))
      expect(schema.dig("properties", "action", "const")).to eq("employee.updated")
      expect(schema.dig("properties", "metadata", "required")).to contain_exactly("employee_id", "changed_fields")
    end
  end
end
