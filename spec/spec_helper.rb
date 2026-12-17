# frozen_string_literal: true

require "asciidoctor"
require "moxml"
require "metanorma-en"

# Helpers for compiling small EN source fragments through the flavour.
module EnSpecHelpers
  # Compilations are memoized across examples: loading the full Metanorma
  # stack is expensive and the fixtures are immutable.
  XML_CACHE = {}

  # An AsciiDoc document header closed by a blank line: +attrs+ are header
  # attribute lines, +body+ the document body.
  def en_source(attrs, body = "== Scope\nText\n")
    attrs = attrs.dup
    title = attrs.delete(:title) || "EN 18220:2026"
    "= #{title}\n" +
      attrs.map { |k, v| ":#{k}: #{v}" }.join("\n") +
      "\n\n#{body}\n"
  end

  # Convert AsciiDoc source through the EN backend to semantic XML.
  def en_xml(source, base_dir: Dir.pwd)
    XML_CACHE[[:xml, source, base_dir]] ||=
      Asciidoctor.load(source, backend: :en, header_footer: true,
                               safe: :unsafe, base_dir: base_dir.to_s).convert
  end

  # Parse XML for XPath: Moxml exposes no namespace removal, so the
  # declarations are stripped from the source first.
  def en_doc(xml)
    Moxml.parse(xml.gsub(/\s+xmlns(:[\w-]+)?="[^"]*"/, ""))
  end

  # Compile an EN source fragment (header attributes + body) to a parsed
  # semantic XML document.
  def en_compile(attrs, body = "== Scope\nText\n", base_dir: Dir.pwd)
    en_doc(en_xml(en_source(attrs, body), base_dir: base_dir))
  end

  # The processor's Asciidoctor leg (memoized per input).
  def en_input_to_isodoc(processor, input)
    XML_CACHE[[:isodoc, processor.short, input]] ||=
      processor.input_to_isodoc(input, "blank.adoc")
  end

  # The EN presentation XML of a semantic XML (memoized).
  def en_presentation(xml)
    XML_CACHE[[:presentation, xml]] ||=
      Metanorma::En::Output.presentation({})
        .convert("blank.xml", xml, true)
  end

  # The attributes of a minimal valid CEN document (offline: no Relaton
  # bibliography lookups, no validation, no file outputs).
  def en_minimal_attrs(extra = {})
    {
      docnumber: "18220", revdate: "2026-06-02", "copyright-year": "2026",
      language: "en", doctype: "international-standard", docstage: "60",
      docsubstage: "60",
      "title-intro-en": "Digital product passport",
      "title-main-en": "Data carriers",
      "title-intro-fr": "Passeport numérique des produits",
      "title-main-fr": "Supports de données",
      "title-intro-de": "Digitaler Produktpass",
      "title-main-de": "Datenträger",
      "library-ics": "35.240.63",
      nodoc: true, novalid: true, "no-isobib": true,
    }.merge(extra)
  end
end

RSpec.configure do |config|
  config.expect_with(:rspec) { |c| c.syntax = :expect }
  config.include EnSpecHelpers
end
