# frozen_string_literal: true

RSpec.describe Moku6::Generators::DocsGenerator do
  let(:config) { Moku6::Config.load({}) }
  let(:catalog) { Moku6::Loader.new("spec/fixtures/catalog_valid").load }

  it "generates a summary table and detail sections" do
    md = described_class.new(catalog, config).render
    expect(md).to include("# Audit Events")
    expect(md).to include("| `employee.updated` |")
    expect(md).to include("## employee.updated — Employee updated")
    expect(md).to include("| employee_id | string | Yes |")
  end
end
