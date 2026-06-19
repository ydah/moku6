# frozen_string_literal: true

RSpec.describe Moku6::Rules::PrivacyMaskingRule do
  let(:config) { Moku6::Config.load({}) }

  def event(data)
    Moku6::Event.new(data, source_path: "x.yaml")
  end

  it "errors when personal data is present but masked_fields is empty" do
    ev = event("action" => "a.b", "privacy" => {"contains_personal_data" => true})
    offenses = described_class.new(config).check(ev)
    expect(offenses.map(&:severity)).to eq([:error])
  end

  it "passes when personal data is present and masked_fields is set" do
    ev = event("action" => "a.b",
      "privacy" => {"contains_personal_data" => true, "masked_fields" => ["x"]})
    expect(described_class.new(config).check(ev)).to be_empty
  end

  it "passes when there is no personal data" do
    ev = event("action" => "a.b", "privacy" => {"contains_personal_data" => false})
    expect(described_class.new(config).check(ev)).to be_empty
  end
end
