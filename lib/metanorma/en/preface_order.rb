# frozen_string_literal: true

module Metanorma
  module En
    # The printed order of an EN preface, by layer:
    #
    # 1. the European layer of the CEN/CENELEC deliverable — the cover
    #    endorsement text (+endorsement+), the European foreword
    #    (+european-foreword+), its endorsement notice
    #    (+endorsement-notice+) and the European annex (+european-annex+,
    #    Annex ZA);
    # 2. the adopted text's own foreword (the ISO/IEC foreword of an
    #    embedded text);
    # 3. the introduction;
    # 4. any further front-matter clauses;
    # 5. the acknowledgements.
    #
    # The layers keep the authored order inside a layer. The section types
    # are set by the EN cleanup from the explicit +type+ markers the
    # documents carry, or from the section titles.
    module PrefaceOrder
      ABSTRACT = "abstract"
      EUROPEAN_TYPES =
        %w(endorsement european-foreword endorsement-notice european-annex)
          .freeze
      EUROPEAN_BASE = 10
      ADOPTED_FOREWORD_RANK = 20
      INTRODUCTION_RANK = 21
      CLAUSE_RANK = 22
      ACKNOWLEDGEMENTS_RANK = 23

      module_function

      # @param node [an XML element node] a preface child.
      # @return [Integer] the lower the earlier.
      def rank(node)
        type = node["type"].to_s
        european = EUROPEAN_TYPES.index(type)
        european and return EUROPEAN_BASE + european

        case node.name
        when "introduction" then INTRODUCTION_RANK
        when "foreword" then ADOPTED_FOREWORD_RANK
        when "acknowledgements" then ACKNOWLEDGEMENTS_RANK
        when ABSTRACT then -1
        else CLAUSE_RANK
        end
      end

      # The children of a preface in printed order (a stable sort: the
      # authored order survives inside a layer). A floating title
      # (presentation XML) travels with the section it heads.
      def sort(children)
        units(children).each_with_index
          .sort_by { |unit, i| [rank(unit.last), i] }
          .flat_map(&:first)
      end

      # Rewrites the preface children in printed order, in place.
      def reorder(preface)
        sort(preface.element_children).reverse_each do |node|
          preface.add_first_child(node.remove)
        end
        preface
      end

      # @return [Array of arrays of XML element nodes] the floating titles
      #   that precede a section grouped with it.
      def units(children)
        units = []
        pending = []
        children.each do |node|
          if node.name == "floating-title" then pending << node
          else
            units << (pending + [node])
            pending = []
          end
        end
        units << pending unless pending.empty?
        units
      end

      # Whether the node belongs to the European layer.
      def european?(node)
        EUROPEAN_TYPES.include?(node["type"].to_s)
      end
    end
  end
end
