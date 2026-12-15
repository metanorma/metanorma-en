# frozen_string_literal: true

require "metanorma/iso/processor"

module Metanorma
  module En
    # The EN processor: the ISO processor with the EN short name and
    # Asciidoctor backend.
    class Processor < Metanorma::Iso::Processor
      def initialize # rubocop:disable Lint/MissingSuper
        @short = :en
        @input_format = :asciidoc
        @asciidoctor_backend = :en
      end

      def version
        "Metanorma::En #{Metanorma::En::VERSION}"
      end
    end
  end
end
