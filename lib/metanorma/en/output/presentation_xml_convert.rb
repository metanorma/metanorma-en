# frozen_string_literal: true

module Metanorma
  module En
    module Output
      # Semantic XML -> presentation XML: the ISO presentation of the
      # adopted text, with the EN localization (English, French, German)
      # and the EN preface laid out in printed order
      # ({Metanorma::En::PrefaceOrder}).
      class PresentationXMLConvert < Metanorma::Iso::Presentation::XMLConvert
        # The preface of an EN document is laid out in printed order: the
        # European layer (endorsement, European foreword, endorsement
        # notice, European annex), the adopted text's foreword, the
        # introduction, the remaining front-matter clauses.
        def preface_rearrange(doc)
          preface = doc.at(ns("//preface")) or return

          Metanorma::En::PrefaceOrder.reorder(preface)
        end

        # The EN i18n packs (en/fr/de) over the ISO pack.
        def i18n_init(lang, script, locale, i18nyaml = nil)
          @i18n = I18n.new(lang, script, locale: locale,
                                       i18nyaml: i18nyaml || @i18nyaml)
        end
      end
    end
  end
end
