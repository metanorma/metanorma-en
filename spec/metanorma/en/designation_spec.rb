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

  it "keeps the printed bare EN designation of an implicit IEC adoption" do
    n = node("docidentifier" => "EN 60065:2014")
    d = described_class.resolve(n)
    expect(d.to_s).to eq("EN IEC 60065:2014")
    expect(d.to_urn).to eq("urn:cen:en:iec:60065:2014")
    expect(described_class.display(d, "EN 60065:2014"))
      .to eq("EN 60065:2014")
  end

  it "prints an explicit EN IEC designation as the input spells it" do
    d = described_class.resolve(node("docidentifier" => "EN IEC 60065:2014"))
    expect(described_class.display(d, "EN IEC 60065:2014"))
      .to eq("EN IEC 60065:2014")
  end

  describe "the CEN/CENELEC deliverable families" do
    {
      { "doctype" => "european-workshop-agreement", "docnumber" => "18186",
        "copyright-year" => "2025" } => "CWA 18186:2025",
      { "doctype" => "technical-specification", "docnumber" => "14541",
        "copyright-year" => "2013" } => "CEN/TS 14541:2013",
      { "doctype" => "technical-specification", "docnumber" => "50131-2-8",
        "copyright-year" => "2012", "en-agency" => "CENELEC" } =>
        "CLC/TS 50131-2-8:2012",
      { "doctype" => "technical-report", "docnumber" => "50572",
        "copyright-year" => "2015" } => "CEN/TR 50572:2015",
      { "doctype" => "technical-report", "docnumber" => "50501-2",
        "copyright-year" => "2012", "en-agency" => "CENELEC" } =>
        "CLC/TR 50501-2:2012",
    }.each do |attrs, designation|
      it "composes #{designation} from #{attrs['doctype']}" do
        expect(described_class.resolve(node(attrs)).to_s).to eq(designation)
      end
    end

    it "composes and prints the Guides" do
      joint = described_class.resolve(
        node("doctype" => "guide", "docnumber" => "5",
             "copyright-year" => "2014"),
      )
      expect(joint).not_to be_nil
      expect(described_class.display(joint)).to eq("CEN-CENELEC Guide 5:2014")

      cen = described_class.resolve(
        node("doctype" => "guide", "docnumber" => "15",
             "copyright-year" => "2016", "en-agency" => "CEN"),
      )
      expect(cen.to_s).to eq("CEN Guide 15:2016")
    end

    it "parses the CEN/TS, CLC/TS, CEN/TR and CLC/TR designations" do
      ["CEN/TS 14541:2013", "CLC/TS 50131-2-8:2012",
       "CEN/TR 50572:2015", "CLC/TR 50501-2:2012",
       "CEN/CLC Guide 5", "CEN Guide 15"].each do |s|
        d = described_class.parse(s)
        expect(d).not_to be_nil
        expect(d.to_s).to eq(s)
      end
    end

    it "accepts the CEN-CENELEC Guide dash spelling" do
      d = described_class.parse("CEN-CENELEC Guide 5")
      expect(d).not_to be_nil
      expect(described_class.display(d)).to eq("CEN-CENELEC Guide 5")
    end
  end
end
