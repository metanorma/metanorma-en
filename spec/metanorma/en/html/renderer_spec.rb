# frozen_string_literal: true

require "spec_helper"

RSpec.describe Metanorma::En::Html::Renderer do
  let(:semantic) do
    en_input_to_isodoc(
      Metanorma::En::Processor.new,
      en_source(en_minimal_attrs),
    )
  end
  let(:presentation) { en_presentation(semantic) }

  it "renders the trilingual CEN/CENELEC cover and the agency wording" do
    html = Metanorma::Core::Isodoc.create(
      :en, presxml: false, html_engine: :document,
           lang: "en", script: "Latn"
    ).convert("document.presentation.xml", presentation, true)

    expect(html).to include("EUROPEAN STANDARD")
    expect(html).to include("NORME EUROPÉENNE")
    expect(html).to include("EUROPÄISCHE NORM")
    expect(html).to include("EN 18220:2026")
    expect(html).to include("Digital product passport")
    expect(html).to include("Passeport numérique des produits")
    expect(html).to include("Digitaler Produktpass")
    expect(html).to include("English version")
    expect(html).to include("CEN-CENELEC Management Centre")
    expect(html).to include("© 2026 CEN All rights of exploitation")
    expect(html).to include("Ref. No. EN 18220:2026 E")
  end

  it "localizes the labels in the three official languages" do
    expect(Metanorma::En::Output::I18n.new("fr", "Latn").get["table_of_contents"])
      .to eq("Table des matières")
    expect(Metanorma::En::Output::I18n.new("de", "Latn").get["european_foreword"])
      .to eq("Europäisches Vorwort")
    expect(Metanorma::En::Output::I18n.new("fr", "Latn").get["european_foreword"])
      .to eq("Avant-propos européen")
  end
end
