# frozen_string_literal: true

require "spec_helper"
require "tmpdir"

RSpec.describe Metanorma::En::Pdf::Render do
  let(:inname) do
    File.join(Dir.mktmpdir, "document.presentation.xml")
  end
  let(:engine) { Metanorma::Output::XslfoPdf.new }

  before do
    allow(Metanorma::Output::XslfoPdf).to receive(:new).and_return(engine)
    allow(engine).to receive(:convert)
  end

  it "hands the shared engine ISO's base stylesheet with the EN override" do
    outname = File.join(Dir.mktmpdir, "document.pdf")
    described_class.new({}).convert(inname, nil, false, outname)
    expect(engine).to have_received(:convert).with(
      inname, outname, Metanorma::En::Pdf.base_stylesheet,
      {
        "--param baseassetpath=" => File.dirname(File.absolute_path(inname)),
        "--xsl-file-override" => Metanorma::En::Pdf::STYLESHEET,
      }
    )
  end

  it "carries the compile's font manifest, alignment and mn2pdf options" do
    outname = File.join(Dir.mktmpdir, "document.pdf")
    options = {
      baseassetpath: "/assets", aligncrosselements: "p,li",
      pdfstylesheet_override: "custom.xsl", pdfownerpassword: "secret",
      mn2pdf: { font_manifest: "/fonts/manifest.json" },
    }
    described_class.new(options).convert(inname, nil, false, outname)
    expect(engine).to have_received(:convert).with(
      inname, outname, Metanorma::En::Pdf.base_stylesheet,
      {
        "--param baseassetpath=" => "/assets",
        "--param align-cross-elements=" => "p li",
        font_manifest: "/fonts/manifest.json",
        "--owner-password" => "secret",
        "--xsl-file-override" => File.expand_path(
          "custom.xsl", File.dirname(File.absolute_path(inname))
        ),
      }
    )
  end

  it "lets a document's own stylesheet replace the flavour's" do
    outname = File.join(Dir.mktmpdir, "document.pdf")
    described_class.new(pdfstylesheet: "/own/en.xsl").convert(inname, nil,
                                                              false, outname)
    expect(engine).to have_received(:convert)
      .with(inname, outname, "/own/en.xsl", anything)
  end

  it "derives the output name from the input when none is given" do
    described_class.new({}).convert(inname)
    expect(engine).to have_received(:convert)
      .with(inname, inname.sub(/\.presentation\.xml\z/, ".pdf"),
            anything, anything)
  end
end
