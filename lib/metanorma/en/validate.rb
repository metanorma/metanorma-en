# frozen_string_literal: true

module Metanorma
  module En
    # The EN validator: the ISO validation profile (the European Standard
    # is the ISO/IEC text with the EN layers: the European foreword, the
    # endorsement notice and the EN annexes).
    class Validate < Iso::Validate
    end
  end
end
