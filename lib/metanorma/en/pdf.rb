# frozen_string_literal: true

require "isodoc"
require "metanorma/output/xslfo"

module Metanorma
  module En
    # Print output: the presentation XML through the shared XSL-FO engine
    # (mn2pdf: Saxon + FOP) with ISO's international-standard stylesheet.
    # The EN cover design override is pending.
    module Pdf
      def self.base_stylesheet
        spec = Gem.loaded_specs["metanorma-iso"] ||
          Gem::Specification.find_by_name("metanorma-iso")
        File.join(spec.gem_dir, "lib", "isodoc", "iso",
                  "iso.international-standard.xsl")
      end

      autoload :Render, "metanorma/en/pdf/render"
    end
  end
end
