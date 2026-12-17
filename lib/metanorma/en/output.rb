# frozen_string_literal: true

require "metanorma-iso"

module Metanorma
  module En
    # The presentation-XML leg and the EN document strings that leg reads.
    # The flavour owns no converter classes in a legacy +lib/isodoc+
    # tree: its presentation converter extends the shared ISO engine's.
    module Output
      autoload :I18n, "metanorma/en/output/i18n"
      autoload :PresentationXMLConvert,
               "metanorma/en/output/presentation_xml_convert"

      module_function

      # @param options [Hash] the compile's converter options
      # @return [PresentationXMLConvert] a fresh EN presentation converter.
      def presentation(options = {})
        PresentationXMLConvert.new(options)
      end
    end
  end
end
