# frozen_string_literal: true

require "metanorma/iso/html"

module Metanorma
  module En
    module Html
      # EN documents render on the ISO document HTML renderer with the EN
      # theme (lib/metanorma/en/themes/en/theme.yaml): the trilingual
      # CEN/CENELEC cover (EUROPEAN STANDARD / NORME EUROPÉENNE /
      # EUROPÄISCHE NORM) and the EN / FR / DE labels.
      class Renderer < Metanorma::Iso::Html::Renderer
        DESIGNATION_TYPES = %w(CEN CENELEC).freeze
        AGENCY_NAMES = {
          "CEN" => "European Committee for Standardization",
          "CENELEC" => "European Committee for Electrotechnical Standardization",
        }.freeze
        TITLE_LANGUAGES = %w(en fr de).freeze

        # Document title in the document's own language first, then
        # English: the document language sets the labels.
        def extract_display_title(bibdata)
          return nil unless bibdata

          ([language] + TITLE_LANGUAGES).uniq.each do |lang|
            text = cover_title(bibdata, lang)
            return text if text.is_a?(String) && !text.empty?
          end
          super
        end

        # The localized deliverable family label (never a raw slug such
        # as "european-standard").
        def extract_doctype(bibdata)
          raw = raw_doctype(bibdata)
          return nil unless raw

          lookup_en_doctype(raw) || super
        end

        # The agency records its own logo; the theme carries the CEN and
        # CENELEC marks.
        def flavor_publishers(_doc_id)
          bibdata = defined?(@document) ? @document&.bibdata : nil
          bibdata ? [en_agency(bibdata)] : []
        end

        # The trilingual CEN/CENELEC cover: the three language titles,
        # the designation, the agency and its exploitation wording.
        def render_coverpage(doc)
          bibdata = doc.bibdata
          return "" unless bibdata

          strings = Metanorma::En::Strings.load(language)
          render_liquid("_en_cover.html.liquid", {
                          "publisher_logos" => publisher_logos_html(doc) || [],
                          "designation" => en_designation(bibdata),
                          "agency" => en_agency(bibdata),
                          "agency_name" => agency_name(bibdata),
                          "cover" => bibdata,
                          "doctype" => extract_doctype(bibdata),
                          "title_en" => cover_title(bibdata, "en"),
                          "title_fr" => cover_title(bibdata, "fr"),
                          "title_de" => cover_title(bibdata, "de"),
                          "cover_version" => strings["cover_version"].to_s,
                          "cover_date" => cover_date(bibdata),
                          "ics" => ics_text(bibdata),
                          "stage" => draft_stage_label(bibdata),
                          "management_centre" => strings["cover_management_centre"].to_s,
                          "copyright" => copyright_line(bibdata),
                          "ref_no" => ref_no(bibdata),
                        })
        end

        # In-body document title above Clause 1 in the document language.
        def render_doc_title(doc)
          bibdata = doc.bibdata
          return nil unless bibdata

          title = extract_display_title(bibdata)
          return nil unless title && !title.empty?

          render_liquid("_standard_doc_title.html.liquid", { "title" => title })
        end

        private

        # The EN i18n packs (en/fr/de) over the ISO pack: the chrome and
        # numbering labels follow the document language.
        def build_i18n(i18nyaml, script)
          Metanorma::En::Output::I18n.new(language, script || "Latn",
                                          i18nyaml: i18nyaml)
        rescue StandardError => e
          record_render_warning("i18n unavailable: #{e.class}: #{e.message}")
          nil
        end

        def raw_doctype(bibdata)
          ext = safe_attr(bibdata, :ext)
          return nil unless ext

          doctypes = Array(safe_attr(ext, :doctype_element))
          return nil if doctypes.empty?

          d = doctypes.find { |x| safe_attr(x, :language) == language } ||
            doctypes.first
          value = safe_attr(d, :value).to_s.strip
          value.empty? ? nil : value
        end

        def lookup_en_doctype(raw)
          dict = Metanorma::En::Strings.doctype_dict(language)
          value = dict[raw] || dict[raw.downcase]
          value.is_a?(String) && !value.empty? ? value : nil
        end

        # The primary EN designation: the CEN/CENELEC docidentifier.
        def en_designation(bibdata)
          chosen = primary_doc_identifier(bibdata)
          chosen && (safe_attr(chosen, :value) ||
                     safe_attr(chosen, :text) ||
                     safe_attr(chosen, :id))
        end

        def en_agency(bibdata)
          type = safe_attr(primary_doc_identifier(bibdata), :type)
          DESIGNATION_TYPES.include?(type) ? type : "CEN"
        end

        def primary_doc_identifier(bibdata)
          ids = Array(safe_attr(bibdata, :doc_identifier))
          ids.find { |i| safe_attr(i, :primary).to_s == "true" } ||
            ids.find { |i| DESIGNATION_TYPES.include?(safe_attr(i, :type)) } ||
            ids.first
        end

        def agency_name(bibdata)
          AGENCY_NAMES[en_agency(bibdata)] ||
            "European Committee for Standardization"
        end

        # The cover date: the approval (confirmed) date when present,
        # otherwise the updated date, as month and year.
        def cover_date(bibdata)
          dates = Array(safe_attr(bibdata, :date))
          %w(confirmed updated published created).each do |type|
            d = dates.find { |x| safe_attr(x, :type) == type }
            raw = d && (cover_date_text(safe_attr(d, :on)) ||
              cover_date_text(safe_attr(d, :text)))
            next if raw.nil? || raw.to_s.strip.empty?

            return Metanorma::En::Strings.month_year(raw, language)
          end
          nil
        end

        def ics_text(bibdata)
          codes = Array(safe_attr(safe_attr(bibdata, :ext), :ics))
            .filter_map { |i| safe_attr(i, :code) }
          codes.empty? ? nil : codes.join("; ")
        end

        # The stage prefix of an unpublished (draft) deliverable:
        # prEN (enquiry, stage 40) / FprEN (formal vote, stage 50).
        def draft_stage_label(bibdata)
          return nil unless cover_draft_stage?(bibdata)

          stages = Array(safe_attr(safe_attr(bibdata, :status), :stage))
          code = stages.filter_map do |s|
            Array(safe_attr(s, :value)).join.strip
          end.find { |v| /\A\d/.match?(v) }
          case code&.to_i
          when 40 then "prEN"
          when 50 then "FprEN"
          else bibdata.cover_stage_abbreviation.to_s
          end
        end

        def copyright_year(bibdata)
          c = Array(safe_attr(bibdata, :copyright)).first
          raw = c && (cover_date_text(safe_attr(c, :from)) ||
            safe_attr(c, :from))
          raw.to_s[/\d{4}/] || cover_date(bibdata).to_s[/\d{4}/]
        end

        def copyright_line(bibdata)
          key = en_agency(bibdata) == "CENELEC" ? "copyright_cenelec" : "copyright_cen"
          template = Metanorma::En::Strings.load(language)[key].to_s
          Metanorma::En::Strings.interpolate(
            template, year: copyright_year(bibdata).to_s,
          )
        end

        def ref_no(bibdata)
          designation = en_designation(bibdata) or return nil
          unless designation.include?(":")
            year = copyright_year(bibdata)
            designation = "#{designation}:#{year}" if year
          end
          lang = language.to_s[0]&.upcase
          ["Ref. No.", designation, lang].compact.join(" ")
        end
      end
    end
  end
end
