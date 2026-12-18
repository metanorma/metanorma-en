# frozen_string_literal: true

module Metanorma
  module En
    class Converter < Iso::Converter
      # The EN designation in the bibliographic data: the Pubid::CenCenelec
      # identifier, typed by the issuing agency (CEN / CENELEC), and its URN.
      module FrontId
        def metadata_id_primary_type(node)
          @en_agency = Designation.agency(node)
        end

        def metadata_id_nonprimary(_node, _xml); end

        # The EN entry of +:docidentifier-additional:+ names the primary
        # designation already: drop the duplicate the generic path writes.
        def metadata_other_id(node, xml)
          super
          xml.parent.xpath("./docidentifier[@type = 'EN' or " \
                           "@type = 'CEN' or @type = 'CENELEC']" \
                           "[not(@primary)]").each(&:remove)
        end

        def metadata_id(node, xml)
          return super unless node.attr("docidentifier")

          identifier = Designation.resolve(node) or return super

          @en_agency ||= Designation.agency(node)
          en_id_out(xml, identifier, node)
        end

        def metadata_id_primary(node, xml)
          identifier = Designation.resolve(node)
          if identifier
            @en_agency ||= Designation.agency(node)
            return en_id_out(xml, identifier, node)
          end

          node.attr("docfile") or return super

          nil
        end

        def en_id_out(xml, identifier, node)
          add_noko_elem(xml, "docidentifier",
                        Designation.display(identifier,
                                            Designation.designation_string(node)),
                        type: Designation.agency(node), primary: "true")
          add_noko_elem(xml, "docidentifier", identifier.to_urn, type: "URN")
        end
      end
    end
  end
end
