# frozen_string_literal: true

require "metanorma/iso/processor"

module Metanorma
  module En
    # The EN processor: the ISO processor with the EN short name,
    # Asciidoctor backend and the flavour's own output legs (the EN
    # presentation converter, HTML theme and PDF cover stylesheet).
    class Processor < Metanorma::Iso::Processor
      def initialize # rubocop:disable Lint/MissingSuper
        @short = :en
        @input_format = :asciidoc
        @asciidoctor_backend = :en
      end

      def version
        "Metanorma::En #{Metanorma::En::VERSION}"
      end

      def use_presentation_xml(ext)
        return true if %i[sts isosts doc docx].include?(ext)

        super
      end

      def output(isodoc_node, inname, outname, format, options = {})
        options_preprocess(options)
        case format
        when :html
          output_html(isodoc_node, inname, outname, options)
        when :pdf
          Metanorma::En::Pdf::Render.new(options)
            .convert(inname, isodoc_node, nil, outname)
        when :presentation
          Metanorma::En::Output.presentation(options)
            .convert(inname, isodoc_node, nil, outname)
        else
          super
        end
      end

      private

      # The document HTML engine with the EN renderer and theme.
      def output_html(isodoc_node, inname, outname, options)
        fonts = { body: options[:bodyfont], header: options[:headerfont],
                  monospace: options[:monospacefont] }.compact
        Metanorma::Core::Isodoc.create(
          :en, presxml: false, html_engine: :document,
               lang: options[:language] || "en",
               script: options[:script] || "Latn",
               fonts: fonts.empty? ? nil : fonts
        ).convert(inname, isodoc_node, nil, outname)
      end
    end
  end
end
