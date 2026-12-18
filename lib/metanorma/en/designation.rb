# frozen_string_literal: true

require "pubid"

module Metanorma
  module En
    # Resolution of the EN designation (a Pubid::CenCenelec identifier) —
    # the CEN/CENELEC European Standard and its deliverable families.
    #
    # Precedence: +:docidentifier:+ verbatim, the EN/CEN/CENELEC entry of
    # +:docidentifier-additional:+, then the designation composed from the
    # agency, the document type and +:docnumber:+/+:copyright-year:+.
    module Designation
      module_function

      # @param node [Asciidoctor::Document]
      # @return [Pubid::CenCenelec::Identifier, nil]
      def resolve(node)
        string = designation_string(node) or return nil
        parse(string)
      end

      def designation_string(node)
        node.attr("docidentifier")&.strip or
          with_year(additional_string(node.attr("docidentifier-additional")),
                    node) or
          composed_string(node)
      end

      # The +:docidentifier-additional:+ template carries no year
      # ("EN:EN ISO {docnumber}"); complete it from the document year.
      def with_year(string, node)
        string or return nil
        return string if /:\d{4}\b/.match?(string)

        year = node.attr("copyright-year") ||
          node.attr("revdate")&.slice(0, 4)
        year ? "#{string}:#{year}" : string
      end

      def additional_string(additional)
        additional&.split(",")&.map(&:strip)&.each do |entry|
          type, value = entry.split(":", 2)
          %w(EN CEN CENELEC).include?(type&.strip) && value and
            return value.strip
        end
        nil
      end

      def composed_string(node)
        prefix = designation_prefix(node) or return nil
        number = node.attr("docnumber") or return nil
        year = node.attr("copyright-year") ||
          node.attr("revdate")&.slice(0, 4)
        s = +"#{prefix} #{number}"
        s << ":#{year}" if year
        s
      end

      def designation_prefix(node)
        agency = agency(node)
        case node.attr("doctype").to_s
        when "european-workshop-agreement" then "CWA"
        when "technical-specification"
          agency == "CENELEC" ? "CLC/TS" : "CEN/TS"
        when "technical-report"
          agency == "CENELEC" ? "CLC/TR" : "CEN/TR"
        when "guide" then guide_prefix(node)
        else draft_prefix(node) || "EN"
        end
      end

      # CEN/CENELEC Guides: +CEN Guide …+ for a CEN guide (declared
      # +:en-agency: CEN+), the joint +CEN-CENELEC Guide …+ otherwise.
      def guide_prefix(node)
        explicit = node.attr("en-agency")&.strip&.upcase
        explicit == "CEN" ? "CEN Guide" : "CEN-CENELEC Guide"
      end

      # Enquiry (prEN) and formal-vote (FprEN) drafts: the CEN stages 40/50.
      def draft_prefix(node)
        case node.attr("docstage").to_s
        when "40" then "prEN"
        when "50" then "FprEN"
        end
      end

      # The issuing body: +:en-agency:+ (CEN | CENELEC), inferred from the
      # designation when declared (EN IEC → CENELEC, EN ISO → CEN);
      # CEN otherwise.
      def agency(node)
        explicit = node.attr("en-agency")
        explicit && !explicit.strip.empty? and return explicit.strip.upcase

        id = node.attr("docidentifier")&.strip.to_s
        id.start_with?("EN IEC") || id.start_with?("CLC") and
          return "CENELEC"
        "CEN"
      end

      def parse(string)
        Pubid::CenCenelec::Identifier.parse(string)
      rescue Pubid::Errors::ParseError, ArgumentError
        # CEN-CENELEC joint guides print with the dash (CEN-CENELEC
        # Guide 5); Pubid's grammar knows the joint publisher as
        # CEN/CLC.
        joint = string.sub(/\ACEN-CENELEC\b/, "CEN/CLC")
        if joint != string
          begin
            return Pubid::CenCenelec::Identifier.parse(joint)
          rescue Pubid::Errors::ParseError, ArgumentError
            return nil
          end
        end
        nil
      end

      # The printed designation: the parsed identifier, with the
      # CEN-CENELEC joint guide restored to its printed dash form, and the
      # bare EN form of an implicit IEC adoption ("EN 60065:2014") kept as
      # printed instead of Pubid's normalised "EN IEC 60065:2014". The
      # identifier and its URN stay the Pubid identifier: both forms name
      # the same document (pubid#874).
      def display(identifier, designation = nil)
        printed = printed_designation(identifier, designation)
        return printed if printed

        identifier.to_s.sub(/\ACEN\/CLC Guide\b/, "CEN-CENELEC Guide")
      end

      # The input form when Pubid's implicit IEC adoption rewrote it: the
      # parsed identifier is the bare EN 60xxx -> EN IEC 60xxx adoption
      # and the designation string is the same identifier without the IEC
      # token.
      def printed_designation(identifier, designation)
        return nil if designation.nil? || designation.empty?
        return nil unless identifier.is_a?(
          Pubid::CenCenelec::Identifiers::AdoptedEuropeanNorm
        )

        normalized = identifier.to_s
        return nil unless normalized.start_with?("EN IEC ")

        text = designation.to_s.strip.gsub(/\s+/, " ")
        text == normalized.sub(/\AEN IEC /, "EN ") ? text : nil
      end

      def undated(designation)
        parse(designation.to_s.gsub(/:\d{4}/, ""))
      end
    end
  end
end
