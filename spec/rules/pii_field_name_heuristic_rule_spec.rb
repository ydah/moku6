# frozen_string_literal: true

RSpec.describe Moku6::Rules::PiiFieldNameHeuristicRule do
  let(:config) { Moku6::Config.load({}) }

  def event(fields, privacy = {"contains_personal_data" => false})
    Moku6::Event.new(
      {"action" => "a.b", "fields" => fields, "privacy" => privacy},
      source_path: "x.yaml"
    )
  end

  it "warns when a PII-looking field is not masked" do
    offenses = described_class.new(config).check(
      event({"email" => {"type" => "string", "required" => true}})
    )
    expect(offenses.map(&:rule)).to eq(["pii_field_name_heuristic"])
    expect(offenses.map(&:severity)).to eq([:warning])
  end

  it "passes when the field is covered by masked_fields" do
    offenses = described_class.new(config).check(
      event(
        {"email" => {"type" => "string", "required" => true}},
        {"contains_personal_data" => true, "masked_fields" => ["before.email"]}
      )
    )
    expect(offenses).to be_empty
  end

  it "passes for non-PII field names" do
    offenses = described_class.new(config).check(
      event({"row_count" => {"type" => "integer", "required" => true}})
    )
    expect(offenses).to be_empty
  end

  it "is disabled when warn_pii_field_names is false" do
    cfg = Moku6::Config.new(
      Moku6::Config::DEFAULTS.merge("rules" => {"warn_pii_field_names" => false})
    )
    offenses = described_class.new(cfg).check(
      event({"email" => {"type" => "string", "required" => true}})
    )
    expect(offenses).to be_empty
  end
end
