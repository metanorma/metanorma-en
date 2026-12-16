# frozen_string_literal: true

require "spec_helper"

RSpec.describe Metanorma::En::Designation do
  def node(attrs = {})
    Struct.new(:attrs) do
      def attr(name)
        attrs[name.to_s]
      end
    end.new(attrs)
  end

  it "parses the EN designation families" do
    ["EN 18220:2026", "EN ISO 14001:2026", "EN IEC 61000-4-6:2014",
     "CEN/TS 14541", "CWA 18186:2025", "prEN 18239:2025",
     "FprEN 45501:2025"].each do |s|
      d = described_class.parse(s)
      expect(d).not_to be_nil
      expect(d.to_s).to eq(s)
    end
  end

  it "infers the agency: EN IEC/CLC is CENELEC, otherwise CEN" do
    expect(described_class.agency(node)).to eq("CEN")
    expect(described_class.agency(node("docidentifier" => "EN IEC 61000-4-6:2014")))
      .to eq("CENELEC")
    expect(described_class.agency(node("en-agency" => "CENELEC")))
      .to eq("CENELEC")
  end

  it "composes the designation from agency, doctype, docnumber and year" do
    expect(described_class.resolve(node("docnumber" => "18220",
                                        "copyright-year" => "2026")).to_s)
      .to eq("EN 18220:2026")
    expect(described_class.resolve(node("docnumber" => "18239",
                                        "docstage" => "40",
                                        "copyright-year" => "2025")).to_s)
      .to eq("prEN 18239:2025")
    expect(described_class.resolve(node("doctype" => "european-workshop-agreement",
                                        "docnumber" => "18186",
                                        "copyright-year" => "2025")).to_s)
      .to eq("CWA 18186:2025")
  end

  it "completes a year-less additional identifier from the document" do
    expect(described_class.resolve(node("docidentifier-additional" => "EN:EN ISO 14001",
                                        "copyright-year" => "2026")).to_s)
      .to eq("EN ISO 14001:2026")
  end
end
