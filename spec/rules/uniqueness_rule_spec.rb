# frozen_string_literal: true

RSpec.describe Moku6::Rules::UniquenessRule do
  let(:config) { Moku6::Config.load({}) }

  def event(action, path)
    Moku6::Event.new({"action" => action}, source_path: path)
  end

  it "errors on a duplicated action" do
    catalog = Moku6::Catalog.new([
      event("a.b", "1.yaml"),
      event("a.b", "2.yaml"),
      event("c.d", "3.yaml")
    ])
    offenses = described_class.new(config).check_catalog(catalog)
    expect(offenses.map(&:action)).to eq(["a.b"])
    expect(offenses.first.severity).to eq(:error)
  end

  it "passes when there are no duplicates" do
    catalog = Moku6::Catalog.new([event("a.b", "1.yaml"), event("c.d", "2.yaml")])
    expect(described_class.new(config).check_catalog(catalog)).to be_empty
  end
end
