# frozen_string_literal: true

require "metanorma/iso/cleanup"

module Metanorma
  module En
    # EN document cleanup: the ISO cleanup with the European-standard
    # layer. The European foreword and the endorsement notice are the
    # preface of the EN document (metanorma/metanorma-en#2); the EN
    # annexes (Annex ZA / ZZ) follow the embedded ISO/IEC text
    # (metanorma/metanorma-en#3).
    class Cleanup < Iso::Cleanup
      def cleanup(xmldoc)
        super
        xmldoc
      end
    end
  end
end
