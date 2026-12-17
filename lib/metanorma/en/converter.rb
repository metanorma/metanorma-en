# frozen_string_literal: true

require "asciidoctor"
require "metanorma-iso"

module Metanorma
  module En
    # The EN Asciidoctor converter: the ISO converter with the EN
    # European-standard layer (the European foreword, the endorsement
    # notice and the EN annexes — metanorma/metanorma-en#2, #3), the EN
    # official languages (en/fr/de) and the EN renderers.
    class Converter < Iso::Converter
      register_for "en"

      autoload :FrontId, "metanorma/en/front_id"
      autoload :Log, "metanorma/en/log"

      include FrontId
      include Log

      # The official languages of CEN and CENELEC: the titles the EN
      # documents carry (English, French and German).
      TITLE_LANGUAGES = %w(en fr de).freeze

      # The CEN/CENELEC agency is the publisher and copyright holder of the
      # EN document (the same agency the designation belongs to).
      def default_publisher
        @en_agency || "CEN"
      end

      def org_abbrev
        super.merge(
          "European Committee for Standardization" => "CEN",
          "European Committee for Electrotechnical Standardization" => "CENELEC",
        )
      end

      # The document titles in the three official languages: the ISO
      # converter reads en/ru/fr; an EN document carries en/fr/de.
      def title(node, xml)
        TITLE_LANGUAGES.each do |lang|
          node.attr("title-main-#{lang}") or next
          title1(node, xml, lang)
        end
      end

      # HTML comes from the document-model engine with the EN renderer
      # and theme (flavor :en).
      def html_converter(node)
        Metanorma::Core::Isodoc.create(
          :en, presxml: false, html_engine: :document,
               lang: node&.attr("language") || "en",
               script: (node && html_extract_attributes(node)[:script]) ||
                 "Latn",
               fonts: document_fonts(node)
        )
      end

      # PDF output: the presentation XML through the flavour's XSL-FO
      # slice (the shared engine with the EN cover stylesheet).
      def pdf_converter(node)
        return nil if node.nil? || node.attr("no-pdf")

        Metanorma::En::Pdf::Render.new(pdf_extract_attributes(node))
      end

      # The presentation XML is the ISO engine's with the EN localization
      # and preface order (Metanorma::En::Output).
      def presentation_xml_converter(node)
        options = if node.nil?
                    {}
                  else
                    html_extract_attributes(node)
                      .merge(output_formats: ::Metanorma::En::Processor.new.output_formats)
                  end
        Metanorma::En::Output.presentation(options)
      end
    end
  end
end
