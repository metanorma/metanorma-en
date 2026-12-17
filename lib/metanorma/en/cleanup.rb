# frozen_string_literal: true

require "metanorma/iso/cleanup"

module Metanorma
  module En
    # EN document cleanup: the ISO cleanup with the European-standard
    # layer.
    #
    # The European foreword, the endorsement notice and the European
    # annex (Annex ZA / ZZ) are the EN layer of the document
    # (metanorma/metanorma-en#2, #3); the EN deliverable family
    # (:doctype:) and the CEN / CENELEC agency drive the boilerplate and
    # the cover (metanorma/metanorma-en#8, #9).
    class Cleanup < Iso::Cleanup
      EUROPEAN_FOREWORD_TYPE = "european-foreword"
      ENDORSEMENT_NOTICE_TYPE = "endorsement-notice"
      ENDORSEMENT_TYPE = "endorsement"
      EUROPEAN_ANNEX_TYPE = "european-annex"
      # The adopted text's own foreword and the introduction are carried
      # as +foreword+ and +introduction+ elements in the preface.
      FOREWORD_LAYER = "foreword"
      INTRODUCTION_LAYER = "introduction"
      # The preface layers and the i18n dictionary keys that name their
      # titles (the flavour's i18n configuration,
      # lib/metanorma/en/i18n/<lang>.yaml): the title recognition reads
      # the dictionaries, never literals.
      LAYER_TITLE_KEYS = {
        EUROPEAN_FOREWORD_TYPE => %w(european_foreword),
        ENDORSEMENT_NOTICE_TYPE => %w(endorsement_notice),
        ENDORSEMENT_TYPE => %w(endorsement),
        EUROPEAN_ANNEX_TYPE => %w(european_annex),
        FOREWORD_LAYER => %w(foreword),
        INTRODUCTION_LAYER => %w(introduction),
      }.freeze
      # The layers that are typed by a +type+ attribute on a clause.
      TYPE_LAYERS = [EUROPEAN_FOREWORD_TYPE, ENDORSEMENT_NOTICE_TYPE,
                     ENDORSEMENT_TYPE, EUROPEAN_ANNEX_TYPE].freeze
      ANNEX_TITLE_KEY = "annex"
      FOREWORD_TITLE_KEY = "foreword"

      # A foreword headed "Foreword" whose text is the CEN/CENELEC one:
      # the European foreword of EN editions printed under the plain
      # title. The CEN Workshop Agreement foreword also cites the
      # CEN/CENELEC Internal Regulations, so the phrases below must be
      # the European Standard's own.
      EUROPEAN_FOREWORD_CONTENT = Regexp.union(
        /status of a national standard/, /taken over as EN /,
        /This document \(EN /, /This European Standard/,
        /CEN members are bound to comply/
      ).freeze

      # The ISO doctype names the conversion sources carry, mapped to the
      # EN deliverable families (:doctype:).
      DOCTYPE_ALIASES = {
        "international-standard" => "european-standard",
        "international-workshop-agreement" => "european-workshop-agreement",
        "standard" => "european-standard",
      }.freeze

      # The CEN/CENELEC (and draft) annexes: Annex ZA, ZB, ZZ.
      EUROPEAN_ANNEX_NUMBER = /\AZ[A-Z]?\z/i.freeze

      # The flavour's i18n dictionaries, one per language.
      def i18n_titles
        @i18n_titles ||= Metanorma::En::Strings::LANGUAGES.to_h do |lang|
          [lang, Metanorma::En::Strings.load(lang)]
        end
      end

      # @return [Hash{String => String}] every dictionary title (folded)
      #   and the layer it names.
      def layer_title_map
        @layer_title_map ||= LAYER_TITLE_KEYS.each_with_object({}) do |(layer, keys), out|
          i18n_titles.each_value do |pack|
            keys.each do |key|
              title = pack[key]
              title.is_a?(String) and
                out[title.strip.downcase] = layer
            end
          end
        end
      end

      # @return [String, nil] the layer a section title names.
      def title_layer(text)
        layer_title_map[text.to_s.strip.downcase]
      end

      def title_text(section)
        text = section.at("./title")&.text.to_s.strip
        text.empty? ? nil : text
      end

      # The Annex ZA titles: the i18n annex word followed by the Annex
      # identifier ("Annex ZA", "Annexe ZA", "Anhang ZA").
      def european_annex_title?(text)
        i18n_titles.each_value.any? do |pack|
          word = pack[ANNEX_TITLE_KEY]
          word.is_a?(String) &&
            /\A#{Regexp.escape(word.strip)}\s+Z[A-Z]?\b/i.match?(text)
        end
      end

      # Whether a title carries the i18n foreword word (the content
      # heuristic below disambiguates the CEN/CENELEC foreword text).
      def foreword_word?(text)
        i18n_titles.each_value.any? do |pack|
          word = pack[FOREWORD_TITLE_KEY]
          word.is_a?(String) &&
            text.downcase.include?(word.strip.downcase)
        end
      end

      def cleanup(xmldoc)
        normalise_doctype(xmldoc)
        super
        european_annex_cleanup(xmldoc)
        xmldoc
      end

      # The ISO doctype names of the converted sources map to the EN
      # deliverable families: an EN document declares :doctype:
      # european-standard, a CWA european-workshop-agreement, and so on.
      def normalise_doctype(xmldoc)
        d = xmldoc.at("//bibdata/ext/doctype") or return
        mapped = DOCTYPE_ALIASES[d.text.to_s.strip]
        mapped or return
        d.children = mapped
      end

      def make_preface(xml, sect)
        super
        front_matter_to_preface(xml)
        preface_layer(xml)
      end

      # The European foreword, the endorsement notice and the European
      # annex are authored as ordinary body sections in some EN wrappers
      # (a +[heading=foreword]+ European foreword, an endorsement notice
      # clause); move them into the preface before the layer pass, typed
      # by layer. The ISO +make_preface+ only moves the first
      # +<foreword>+ it finds — which is the empty placeholder a
      # preamble/review block leaves behind — so the rest stay in
      # +sections+.
      def front_matter_to_preface(xml)
        clauses = sections_front_matter(xml)
        clauses.empty? and return
        preface = find_preface(xml) or return
        clauses.each { |c| move_front_matter(preface, c) }
      end

      def find_preface(xml)
        xml.at("//preface") ||
          xml.at("//sections")&.add_previous_sibling("<preface/>")&.first
      end

      def move_front_matter(preface, clause)
        layer = front_matter_layer(clause) or return
        clause["type"] = layer unless layer == FOREWORD_LAYER
        preface.add_child(clause.remove)
      end

      # The EN front-matter sections still sitting at the top of the body:
      # the leading elements before the Scope clause whose titles name an
      # EN layer.
      def sections_front_matter(xml)
        found = []
        xml.xpath("//sections/*").each do |c|
          break if c["type"] == "scope"

          c.name == "clause" || c.name == "foreword" or next
          found << c if front_matter_layer(c)
        end
        found
      end

      # @return [String, nil] the preface layer of a front-matter section,
      #   by its explicit type, its i18n title, or its content.
      def front_matter_layer(clause)
        explicit = clause["type"].to_s
        TYPE_LAYERS.include?(explicit) and return explicit

        text = title_text(clause) or return nil
        typed_layer(text, clause)
      end

      # @return [String, nil] the EN layer type a section takes by its
      #   title (or the European foreword content heuristic).
      def typed_layer(text, section)
        layer = title_layer(text)
        layer && TYPE_LAYERS.include?(layer) and return layer
        european_annex_title?(text) and return EUROPEAN_ANNEX_TYPE
        european_foreword_content?(section, text) and return EUROPEAN_FOREWORD_TYPE
        nil
      end

      def european_foreword_content?(section, title)
        foreword_word?(title) &&
          EUROPEAN_FOREWORD_CONTENT.match?(section.text)
      end

      # The preface of an EN document: every section typed by layer (the
      # explicit +type+ markers win, titles otherwise), the European
      # foreword normalized to a +clause+ element (it carries the
      # endorsement notice and Annex ZA as subclauses), the layers in
      # printed order ({PrefaceOrder}), the empty placeholder foreword
      # dropped.
      def preface_layer(xml)
        preface = xml.at("//preface") or return
        empty_foreword_cleanup(preface)
        type_preface_sections(preface)
        normalize_preface_layers(preface)
        Metanorma::En::PrefaceOrder.reorder(preface)
      end

      def type_preface_sections(preface)
        preface.xpath("./*[self::clause or self::foreword]").each do |s|
          type_section(s)
          type_european_subsections(s) if s["type"] == EUROPEAN_FOREWORD_TYPE
        end
      end

      def type_section(section)
        section["type"] && !section["type"].to_s.empty? and return
        empty_foreword?(section) and return

        text = title_text(section) or return
        type = typed_layer(text, section) or return
        section["type"] = type
      end

      # The endorsement notice and Annex ZA are subclauses of the
      # European foreword.
      def type_european_subsections(european)
        european.xpath("./*[self::clause or self::foreword]")
          .each { |s| type_section(s) }
      end

      # The European foreword, endorsement notice and European annex are
      # preface clauses (the ISO foreword content model carries no
      # subclauses); a typed foreword element becomes a clause.
      def normalize_preface_layers(preface)
        preface.xpath("./*[self::foreword][@type]").each do |c|
          c.name = "clause"
        end
        preface.xpath("./*[self::clause][@type = '#{EUROPEAN_FOREWORD_TYPE}']")
          .each { |c| type_european_subsections(c) }
      end

      # The standoc foreword placeholder (an untyped, content-less
      # +foreword+: the preamble/review block of the source) is dropped;
      # the annotations it carries survive as preface children for the
      # review cleanup to collect.
      def empty_foreword_cleanup(preface)
        preface.xpath(".//foreword[not(@type)]").each do |w|
          empty_foreword?(w) or next
          annotations = w.xpath(".//annotation")
          w.remove
          host = preface.at("./clause | ./foreword")
          annotations.each do |a|
            host ? host.add_child(a) : preface.add_child(a)
          end
        end
      end

      def empty_foreword?(foreword)
        foreword.xpath("./p | ./ul | ./ol | ./dl | ./table | ./figure | " \
                       "./formula | ./example | ./note | ./admonition | " \
                       "./sourcecode | ./quote | ./clause | ./terms | " \
                       "./definitions | ./references").empty?
      end

      # The European annexes (Annex ZA / ZZ) are typed in the body.
      def european_annex_cleanup(xmldoc)
        xmldoc.xpath("//annex").each do |a|
          european_annex?(a) or next
          a["type"] ||= EUROPEAN_ANNEX_TYPE
        end
      end

      def european_annex?(annex)
        EUROPEAN_ANNEX_NUMBER.match?(annex["number"].to_s.strip) ||
          european_annex_title?(title_text(annex).to_s)
      end

      # Only the adopted text's foreword takes the localized "Foreword"
      # title; the European foreword keeps its own.
      def replace_title(doc, xpath, text, first = false) # rubocop:disable Style/OptionalBooleanParameter
        xpath == "//foreword" or return super

        replace_title(doc, "//foreword[not(@type)]", text, first)
      end

      # The CEN or CENELEC exploitation notice, in the document language:
      # the issuing agency comes from the primary identifier.
      def boilerplate_file(xmldoc)
        lang = @lang.to_s
        agency = boilerplate_agency(xmldoc)
        candidates(lang, agency).each do |name|
          path = File.join(@libdir, name)
          return path if File.exist?(path)
        end
        File.join(@libdir, "boilerplate.adoc")
      end

      def candidates(lang, agency)
        lang_suffix = { "fr" => "-fr", "de" => "-de" }.fetch(lang, "")
        agency_suffix = agency == "CENELEC" ? "-cenelec" : ""
        out = []
        out << "boilerplate#{agency_suffix}#{lang_suffix}.adoc"
        out << "boilerplate#{lang_suffix}.adoc"
        out << "boilerplate#{agency_suffix}.adoc" unless agency_suffix.empty?
        out << "boilerplate.adoc"
        out.uniq
      end

      def boilerplate_agency(xmldoc)
        ids = xmldoc.xpath("//bibdata/docidentifier")
        id = ids.find { |i| i["primary"].to_s == "true" } || ids.first
        type = id && id["type"].to_s
        return type if %w(CEN CENELEC).include?(type)

        publisher = xmldoc.at("//bibdata/contributor" \
                              "[role/@type = 'publisher']/organization/" \
                              "abbreviation")&.text.to_s
        publisher.upcase.include?("CENELEC") ? "CENELEC" : "CEN"
      end
    end
  end
end
