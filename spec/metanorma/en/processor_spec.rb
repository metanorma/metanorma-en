# frozen_string_literal: true

require "spec_helper"

RSpec.describe Metanorma::En::Processor do
  registry = Metanorma::Registry.instance
  processor = registry.find_processor(:en)

  it "registers against metanorma" do
    expect(processor).not_to be_nil
  end

  it "registers the HTML, PDF, DOC and DOCX output formats" do
    expect(processor.output_formats.keys)
      .to include(:html, :pdf, :doc, :docx, :presentation, :xml, :rxl)
  end

  it "registers version against metanorma" do
    expect(processor.version.to_s).to match(%r{^Metanorma::En })
  end

  it "registers in the metanorma-core flavor table" do
    flavor = Metanorma::Core::Flavors.find(:en)
    expect(flavor.model_root).to eq(Metanorma::Iso::Document::Root)
    expect(flavor.html_engine).to eq(:document)
    expect(flavor.renderers[:pdf]).to eq(Metanorma::En::Pdf::Render)
    expect(flavor.renderers[:html].call(Metanorma::En::Document::Root.new))
      .to eq(Metanorma::En::Html::Renderer)
  end

  it "generates EN XML from a blank document" do
    input = en_source(en_minimal_attrs)
    xml = en_input_to_isodoc(processor, input)
    doc = en_doc(xml)
    expect(doc.root["flavor"]).to eq("en")
    expect(doc.at("//bibdata/ext/flavor").text).to eq("en")
    id = doc.at("//bibdata/docidentifier[@primary = 'true']")
    expect(id["type"]).to eq("CEN")
    expect(id.text).to eq("EN 18220:2026")
  end

  it "keeps the printed EN 60065:2014 designation of the implicit IEC adoption" do
    attrs = en_minimal_attrs(
      {
        docnumber: "60065", revdate: "2014-12",
        "copyright-year": "2014", "en-agency": "CENELEC",
        "docidentifier-additional": "EN:EN {docnumber}:{copyright-year}",
      },
    )
    xml = en_input_to_isodoc(processor, en_source(attrs))
    doc = en_doc(xml)
    id = doc.at("//bibdata/docidentifier[@primary = 'true']")
    expect(id["type"]).to eq("CENELEC")
    expect(id.text).to eq("EN 60065:2014")
    expect(doc.at("//bibdata/docidentifier[@type = 'URN']").text)
      .to eq("urn:cen:en:iec:60065:2014")
  end

  it "generates the presentation XML through the EN converter" do
    input = en_source(en_minimal_attrs)
    xml = en_input_to_isodoc(processor, input)
    doc = en_doc(en_presentation(xml))
    expect(doc.root["type"]).to eq("presentation")
    expect(doc.at("//bibdata/docidentifier[@primary = 'true']").text)
      .to eq("EN 18220:2026")
  end

  it "ships the EN PDF overlay stylesheet" do
    xsl = Metanorma::En::Pdf::STYLESHEET
    expect(xsl).to eq(
      File.expand_path("../../../lib/metanorma/en/pdf/xsl/en.xsl", __dir__),
    )
    expect(File).to exist(xsl)
    expect(Moxml.parse(File.read(xsl))).to be_a(Moxml::Document)
  end

  it "registers the EN HTML theme (CEN/CENELEC publishers, trilingual cover)" do
    require "metanorma/html"
    theme = Metanorma::Html::Theme.load(:en)
    expect(theme.publisher_name).to eq("CEN-CENELEC")
    expect(theme.publishers).to eq(%w(CEN CENELEC))
    expect(theme.resource_dirs.any? do |dir|
      File.file?(File.join(dir, "templates", "_en_cover.html.liquid"))
    end).to be(true)
    expect(theme.logo_file(publisher: "CEN", use: "cover",
                           style: "color-light")).to eq("cen-logo.svg")
    expect(theme.logo_file(publisher: "CENELEC", use: "cover",
                           style: "color-light")).to eq("cenelec-logo.svg")
    expect(File).to exist(theme.resolve_logo_asset("cen-logo.svg"))
    expect(File).to exist(theme.resolve_logo_asset("cenelec-logo.svg"))
  end

  it "validates the EN deliverable families and rejects others" do
    expect(Metanorma::En::Validate::EN_DOCTYPES).to include(
      "european-standard", "european-workshop-agreement",
      "technical-specification", "technical-report", "guide"
    )
    expect(Metanorma::En::Validate.instance_method(:validation_flavor).owner)
      .to eq(Metanorma::En::Validate)
  end
end
