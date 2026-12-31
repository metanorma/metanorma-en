# frozen_string_literal: true

require "metanorma/output"
require "metanorma/output/xslfo"

module Metanorma
  module En
    # Print output: the presentation XML rendered through the shared
    # XSL-FO engine (mn2pdf: Saxon + FOP) with the EN cover stylesheet
    # layered over ISO's international-standard stylesheet.
    module Pdf
      # EN-specific XSL-FO override: the CEN/CENELEC trilingual cover
      # (EUROPEAN STANDARD / NORME EUROPÉENNE / EUROPÄISCHE NORM,
      # designation and date, the three titles, the agency's management
      # centre and exploitation notice) and the suppression of the ISO
      # inner cover page.
      STYLESHEET = File.expand_path("pdf/xsl/en.xsl", __dir__)

      # The ISO base XSL-FO stylesheet that EN layers over.
      def self.base_stylesheet
        spec = Gem.loaded_specs["metanorma-iso"] ||
          Gem::Specification.find_by_name("metanorma-iso")
        File.join(spec.gem_dir, "lib", "metanorma", "iso", "xsl",
                  "iso.international-standard.xsl")
      end

      autoload :Render, "metanorma/en/pdf/render"
    end
  end
end
