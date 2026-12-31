# frozen_string_literal: true

require "metanorma/output"
require "pathname"

module Metanorma
  module En
    module Pdf
      # XSL-FO rendering of the presentation XML: the shared engine
      # (Metanorma::Output::XslfoPdf, mn2pdf) with ISO's base stylesheet
      # and the EN override stylesheet, plus the compile's fontist
      # manifest, asset path, cross-element alignment, and mn2pdf options.
      class Render
        MN2PDF_OPTIONS = Metanorma::Output::XslfoConvert::MN2PDF_OPTIONS
        MN_OPTIONS_KEY = Metanorma::Output::XslfoConvert::MN_OPTIONS_KEY
        FONT_MANIFEST_KEY = Metanorma::Output::XslfoConvert::MN2PDF_FONT_MANIFEST
        STYLESHEET_KEY = :pdfstylesheet
        OVERRIDE_OPTION = "--xsl-file-override"
        PATH_OPTIONS = [OVERRIDE_OPTION].freeze
        ALIGN_CROSS_ELEMENTS_KEY = :aligncrosselements
        ALIGN_CROSS_ELEMENTS_OPTION = "--param align-cross-elements="
        BASE_ASSET_PATH_OPTION = "--param baseassetpath="

        def initialize(options = {})
          @options = options
          @base_dir = nil
        end

        # Processor/compile path: presentation XML file in, PDF out.
        def convert(inname, _node = nil, _debug = nil, outname = nil)
          @base_dir = File.dirname(File.absolute_path(inname))
          outname ||= inname.sub(/(\.presentation)?\.xml\z/, ".pdf")
          Metanorma::Output::XslfoPdf.new.convert(
            inname, outname, stylesheet, engine_options
          )
        end

        private

        # A document's own stylesheet (+:pdf-stylesheet:+) replaces the ISO
        # base stylesheet; otherwise ISO's base stylesheet pairs with the
        # EN override ({Pdf::STYLESHEET}).
        def stylesheet
          override = @options[STYLESHEET_KEY]
          override ? resolve_path(override) : Pdf.base_stylesheet
        end

        def engine_options
          base = {
            BASE_ASSET_PATH_OPTION => asset_path,
            ALIGN_CROSS_ELEMENTS_OPTION => alignment,
            FONT_MANIFEST_KEY => font_manifest,
          }.compact
          unless @options[STYLESHEET_KEY]
            base[OVERRIDE_OPTION] = Pdf::STYLESHEET
          end
          base.merge(command_options)
        end

        def asset_path
          @options[:baseassetpath] || @base_dir
        end

        # The elements whose cross-references are aligned, as mn2pdf takes
        # them (space-separated).
        def alignment
          elements = @options[ALIGN_CROSS_ELEMENTS_KEY].to_s
          elements.empty? ? nil : elements.tr(",", " ")
        end

        def font_manifest
          @options.dig(MN_OPTIONS_KEY, FONT_MANIFEST_KEY)
        end

        # mn2pdf's own command-line options, as the compile set them.
        def command_options
          MN2PDF_OPTIONS.each_with_object({}) do |(key, option), opts|
            next if key == STYLESHEET_KEY

            value = @options[key]
            value and opts[option] = option_path(option, value)
          end
        end

        # A path option the compile did not absolutize resolves against
        # the presentation XML's directory.
        def option_path(option, value)
          PATH_OPTIONS.include?(option) ? resolve_path(value) : value
        end

        def resolve_path(value)
          if Pathname.new(value).absolute?
            value
          else
            File.expand_path(value, @base_dir)
          end
        end
      end
    end
  end
end
