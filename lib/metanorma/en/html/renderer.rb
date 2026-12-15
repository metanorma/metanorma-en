# frozen_string_literal: true

require "metanorma/iso/html"

module Metanorma
  module En
    module Html
      # EN documents render on the ISO document HTML renderer; the EN
      # theme (European Standard cover, CEN/CENELEC branding) is a
      # metanorma-document theme registered with the theme system.
      class Renderer < Metanorma::Iso::Html::Renderer
      end
    end
  end
end
