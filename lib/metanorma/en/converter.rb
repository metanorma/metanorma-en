# frozen_string_literal: true

require "asciidoctor"
require "metanorma-iso"

module Metanorma
  module En
    # The EN Asciidoctor converter: the ISO converter with the EN
    # European-standard layer (the European foreword, the endorsement
    # notice and the EN annexes — metanorma/metanorma-en#2, #3).
    class Converter < Iso::Converter
      register_for "en"

      autoload :FrontId, "metanorma/en/front_id"

      include FrontId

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
    end
  end
end
