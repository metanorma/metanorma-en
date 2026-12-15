# frozen_string_literal: true

module Metanorma
  module En
    module Pdf
      # XSL-FO rendering of the presentation XML: the shared engine
      # (Metanorma::Output::XslfoPdf, mn2pdf) with ISO's international-
      # standard stylesheet.
      class Render
        def initialize(options = {})
          @options = options
        end

        # Processor/compile path: presentation XML file in, PDF out.
        def convert(inname, _node = nil, _debug = nil, outname = nil)
          base_dir = File.dirname(File.absolute_path(inname))
          outname ||= inname.sub(/(\.presentation)?\.xml\z/, ".pdf")
          Metanorma::Output::XslfoPdf.new.convert(
            inname, outname, stylesheet, engine_options(base_dir)
          )
        end

        private

        def stylesheet
          @options[:pdfstylesheet] || Pdf.base_stylesheet
        end

        def engine_options(base_dir)
          opts = {}
          asset = @options[:baseassetpath] || base_dir
          opts["--param baseassetpath="] = asset if asset
          elements = @options[:aligncrosselements].to_s
          unless elements.empty?
            opts["--param align-cross-elements="] = elements.tr(",", " ")
          end
          opts
        end
      end
    end
  end
end
