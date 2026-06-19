# frozen_string_literal: true

RSpec.describe Moku6::Linter do
  let(:config) { Moku6::Config.load({}) }

  it "reports no errors for a valid catalog" do
    catalog = Moku6::Loader.new("spec/fixtures/catalog_valid").load
    result = described_class.new(catalog, config).run
    expect(result.errors).to be_empty
  end

  it "detects errors in an invalid catalog" do
    catalog = Moku6::Loader.new("spec/fixtures/catalog_invalid").load
    result = described_class.new(catalog, config).run
    expect(result.errors?).to be(true)
    rules = result.errors.map(&:rule).uniq
    expect(rules).to include("privacy_masking")
    expect(rules).to include("action_naming")
  end
end
