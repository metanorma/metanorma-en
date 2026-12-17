# frozen_string_literal: true

require "spec_helper"
require "tmpdir"
require "fileutils"

RSpec.describe Metanorma::En::Cleanup do
  let(:en_body) do
    <<~ADOC
      ****
      Internal conversion note.
      ****

      [heading=foreword,keeptitle=true]
      == European foreword

      This European Standard shall be given the status of a national standard.

      [.preface,type=endorsement-notice]
      == Endorsement notice

      The text of ISO 18220:2026 has been approved by CEN.

      == Scope

      Text.

      [[annex_ZA]]
      [appendix,obligation=informative,number=ZA]
      == Relationship between this European Standard and the essential requirements

      Text.
    ADOC
  end

  let(:doc) { en_compile(en_minimal_attrs, en_body) }

  it "types the European foreword and the endorsement notice in the preface" do
    preface = doc.at("//preface")
    layers = preface.xpath("./*").map do |n|
      [n.name, n["type"]].compact.join("/")
    end
    expect(layers).to eq(%w(clause/european-foreword
                            clause/endorsement-notice))
    expect(preface.at("./clause[@type = 'european-foreword']/title").text)
      .to eq("European foreword")
    expect(preface.at("./clause[@type = 'endorsement-notice']/title").text)
      .to eq("Endorsement notice")
  end

  it "drops the empty placeholder foreword" do
    expect(doc.at("//preface/foreword")).to be_nil
  end

  it "types Annex ZA as the European annex" do
    za = doc.at("//annex[@anchor = 'annex_ZA']")
    expect(za).not_to be_nil
    expect(za["type"]).to eq("european-annex")
  end

  it "emits the EN designation, agency and the CEN exploitation notice" do
    id = doc.at("//bibdata/docidentifier[@primary = 'true']")
    expect(id["type"]).to eq("CEN")
    expect(id.text).to eq("EN 18220:2026")
    expect(doc.at("//bibdata/docidentifier[@type = 'URN']").text)
      .to eq("urn:cen:en:18220:2026")
    publisher = doc.at("//bibdata/contributor[role/@type = 'publisher']" \
                       "/organization/abbreviation")
    expect(publisher.text).to eq("CEN")
    expect(doc.at("//boilerplate/copyright-statement").text)
      .to include("© 2026 CEN All rights of exploitation")
  end

  it "emits the French and German titles of the official languages" do
    langs = doc.xpath("//bibdata/title[@type = 'title-main']")
      .map { |t| t["language"] }
    expect(langs).to include("en", "fr", "de")
    expect(doc.at("//bibdata/title[@language = 'de' " \
                  "and @type = 'title-main']").text).to eq("Datenträger")
  end

  it "normalizes the doctype to the EN deliverable family" do
    expect(doc.at("//bibdata/ext/doctype").text).to eq("european-standard")
  end

  describe "the CENELEC agency" do
    let(:cenelec) do
      en_compile(en_minimal_attrs(
                   docnumber: "61000-4-6", "copyright-year": "2014",
                   docidentifier: "EN IEC 61000-4-6:2014",
                 ))
    end

    it "types the identifier, publisher and copyright as CENELEC" do
      id = cenelec.at("//bibdata/docidentifier[@primary = 'true']")
      expect(id["type"]).to eq("CENELEC")
      expect(id.text).to eq("EN IEC 61000-4-6:2014")
      publisher = cenelec.at("//bibdata/contributor" \
                             "[role/@type = 'publisher']/organization/" \
                             "abbreviation")
      expect(publisher.text).to eq("CENELEC")
      expect(cenelec.at("//boilerplate/copyright-statement").text)
        .to include("© 2014 CENELEC All rights of exploitation")
    end
  end

  describe "the French edition" do
    let(:fr_body) do
      <<~ADOC
        [heading=foreword,keeptitle=true]
        == Avant-propos européen

        La présente norme européenne doit être mise en oeuvre.

        == Domaine d'application

        Texte.
      ADOC
    end

    it "types the European foreword by its French title and uses the French boilerplate" do
      fr = en_compile(en_minimal_attrs(language: "fr"), fr_body)
      expect(fr.at("//preface/clause[@type = 'european-foreword']/title").text)
        .to eq("Avant-propos européen")
      expect(fr.at("//boilerplate/copyright-statement").text)
        .to include("© 2026 CEN Tous droits")
    end
  end

  describe "a CEN Workshop Agreement" do
    it "keeps the deliverable Foreword and the CWA designation" do
      body = <<~ADOC
        .Foreword

        This CEN Workshop Agreement has been developed in accordance with
        the CEN-CENELEC Guide 29 and the CEN/CENELEC Internal Regulations.

        == Scope

        Text.
      ADOC
      cwa = en_compile(
        en_minimal_attrs(doctype: "european-workshop-agreement",
                         docnumber: "18186", "copyright-year": "2025"),
        body,
      )
      expect(cwa.at("//preface/foreword")).not_to be_nil
      expect(cwa.at("//preface/clause[@type = 'european-foreword']")).to be_nil
      expect(cwa.at("//bibdata/docidentifier[@primary = 'true']").text)
        .to eq("CWA 18186:2025")
      expect(cwa.at("//bibdata/ext/doctype").text)
        .to eq("european-workshop-agreement")
    end
  end

  describe "the official-language dictionaries" do
    it "carries the EN layer and deliverable labels in en, fr and de" do
      Metanorma::En::Strings::LANGUAGES.each do |lang|
        strings = Metanorma::En::Strings.load(lang)
        expect(strings["european_foreword"]).to be_a(String)
        expect(strings["endorsement_notice"]).to be_a(String)
        expect(strings["european_annex"]).to be_a(String)
        expect(strings.dig("doctype_dict", "european-standard")).to be_a(String)
        expect(strings.dig("doctype_dict", "european-workshop-agreement"))
          .to be_a(String)
        expect(strings.dig("doctype_dict", "guide")).to be_a(String)
      end
      expect(Metanorma::En::Strings.load("en")["european_foreword"])
        .to eq("European foreword")
      expect(Metanorma::En::Strings.load("fr")["european_foreword"])
        .to eq("Avant-propos européen")
      expect(Metanorma::En::Strings.load("de")["european_foreword"])
        .to eq("Europäisches Vorwort")
      expect(Metanorma::En::Strings.load("de")["endorsement_notice"])
        .to eq("Anerkennungsvermerk")
    end

    it "reads the English labels for any other language" do
      expect(Metanorma::En::Strings.load("es"))
        .to eq(Metanorma::En::Strings.load("en"))
    end
  end

  describe "embedding the adopted ISO/IEC text" do
    embed_dir = Dir.mktmpdir
    after(:all) { FileUtils.remove_entry(embed_dir) if File.directory?(embed_dir) }
    let(:dir) { embed_dir }
    let(:embedded) do
      <<~ADOC
        = ISO 14001:2026
        :docnumber: 14001
        :copyright-year: 2026
        :docstage: 60
        :doctype: international-standard
        :language: en
        :title-intro-en: Environmental management systems
        :title-main-en: Requirements with guidance for use
        :mn-document-class: iso
        :nodoc: true
        :novalid: true
        :no-isobib: true

        == Scope

        This document specifies requirements for an environmental management system.
      ADOC
    end

    let(:wrapper) do
      <<~ADOC
        = EN ISO 14001:2026
        :docnumber: 14001
        :docidentifier-additional: EN:EN ISO {docnumber}
        :copyright-year: 2026
        :docstage: 60
        :doctype: european-standard
        :language: en
        :title-intro-en: Environmental management systems
        :title-main-en: Requirements with guidance for use
        :mn-document-class: en
        :nodoc: true
        :novalid: true
        :no-isobib: true

        [heading=foreword,keeptitle=true]
        == European foreword

        This document (EN ISO 14001:2026) has been prepared by Technical Committee ISO/TC 207.

        [.preface,type=endorsement-notice]
        == Endorsement notice

        The text of ISO 14001:2026 has been approved by CEN as EN ISO 14001:2026 without any modification.

        embed::embedded.adoc[]

        [appendix,obligation=informative,number=ZA]
        == Relationship between this European Standard and the essential requirements

        Text.
      ADOC
    end

    let(:doc) do
      File.write(File.join(dir, "embedded.adoc"), embedded)
      en_doc(en_xml(wrapper, base_dir: dir))
    end

    it "keeps the EN designation and relates the embedded text as derivedFrom" do
      id = doc.at("//bibdata/docidentifier[@primary = 'true']")
      expect(id["type"]).to eq("CEN")
      expect(id.text).to eq("EN ISO 14001:2026")
      derived = doc.at("//bibdata/relation[@type = 'derivedFrom']/bibitem")
      expect(derived).not_to be_nil
      expect(derived.at("./docidentifier").text).to include("ISO 14001:2026")
    end

    it "keeps the embedded body and the EN preface layers around it" do
      expect(doc.at("//sections/clause[@type = 'scope']").text)
        .to include("environmental management system")
      layers = doc.at("//preface").xpath("./*").map do |n|
        [n.name, n["type"]].compact.join("/")
      end
      expect(layers).to eq(%w(clause/european-foreword
                              clause/endorsement-notice))
      expect(doc.at("//annex[@number = 'ZA']")).not_to be_nil
    end
  end
end
