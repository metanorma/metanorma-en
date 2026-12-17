# frozen_string_literal: true

require "metanorma/iso"

module Metanorma
  module En
    # The EN validator: the ISO validation profile with the CEN/CENELEC
    # deliverable families as the document types.
    class Validate < Iso::Validate
      # The EN deliverable families: EN, CWA, CEN/TS, CLC/TS, CEN/TR,
      # CLC/TR, Guides, and their amendments.
      EN_DOCTYPES = %w(
        european-standard european-workshop-agreement
        technical-specification technical-report guide
        amendment technical-corrigendum
      ).freeze

      def content_validate(doc)
        super
        doctype_validate(doc.root)
      end

      def doctype_validate(root)
        id = root.at("//bibdata/docidentifier[@primary = 'true']")&.text.to_s
        EN_DOCTYPES.include?(@doctype) or doctype_log(@doctype, id)
      end

      def doctype_log(doctype, id)
        @log.add("EN_2", nil, params: [doctype || "(none)"])
        warn "EN: #{id}: #{doctype} is not a recognised EN document type"
      end

      def validation_flavor
        "en"
      end

      # EN_2 governs the document types (the ISO DoctypeRule would flag
      # every EN deliverable family); the ISO preface structure rules
      # assume a plain ISO foreword ahead of the European layer, which an
      # EN document replaces with its European foreword clause.
      def validation_profile
        Metanorma::Iso::Validation::Profile.new(
          name: "en",
          except_codes: %w(ISO_5 ISO_23 ISO_28 ISO_32 ISO_33 ISO_34 ISO_36
                           ISO_37 ISO_38 ISO_40 ISO_41 ISO_57),
        )
      end
    end
  end
end
