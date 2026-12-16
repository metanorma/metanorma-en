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
    end
  end
end
