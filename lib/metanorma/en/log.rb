# frozen_string_literal: true

module Metanorma
  module En
    class Converter < Iso::Converter
      # EN log messages, merged into the ISO set.
      module Log
        EN_LOG_MESSAGES = {
          # rubocop:disable Naming/VariableNumber
          EN_1: { category: "Document Attributes",
                  error: "no EN designation could be determined for " \
                         "document number %s: set :docidentifier:, the EN " \
                         "entry of :docidentifier-additional: (e.g. " \
                         "EN:EN ISO {docnumber}) or :docnumber:",
                  severity: 1 },
          EN_2: { category: "Document Attributes",
                  error: "%s is not a recognised EN document type " \
                         "(expected one of european-standard, " \
                         "european-workshop-agreement, " \
                         "technical-specification, technical-report, guide)",
                  severity: 2 },
          # rubocop:enable Naming/VariableNumber
        }.freeze
        Ractor.make_shareable(EN_LOG_MESSAGES)

        def log_messages
          super.merge(EN_LOG_MESSAGES)
        end
      end
    end
  end
end
