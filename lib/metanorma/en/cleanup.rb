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
      # The CEN/CENELEC boilerplate in the official languages: English,
      # French and German.
      def boilerplate_file(_xmldoc)
        file = case @lang
               when "fr" then "boilerplate-fr.adoc"
               when "de" then "boilerplate-de.adoc"
               else "boilerplate.adoc"
               end
        File.join(@libdir, file)
      end

      def cleanup(xmldoc)
        super
        xmldoc
      end
    end
  end
end
