# frozen_string_literal: true

require "metanorma-core"
require "metanorma/iso/document"

module Metanorma
  module En
    # The EN document model: the ISO document model (the European Standard
    # carries the ISO/IEC text as its body and annexes; the EN layer lives
    # in the preface and the EN annexes).
    module Document
      Root = Metanorma::Iso::Document::Root
    end
  end
end

Metanorma::Core::Flavors.register(Metanorma::Core::Flavor.new(
                                    name: :en,
                                    gem: "metanorma-en",
                                    model_root: Metanorma::En::Document::Root,
                                    processor: defined?(Metanorma::En::Processor) ? Metanorma::En::Processor : nil,
                                    renderers: {
                                      html: lambda do |_document, **_options|
                                        Metanorma::En::Html::Renderer
                                      end,
                                      pdf: Metanorma::En::Pdf::Render,
                                    },
                                    html_engine: :document,
                                  ))

# The flavour's HTML theme (themes/en/theme.yaml), registered with the
# metanorma-document theme system; the EN renderer resolves the theme by
# flavor name.
begin
  require "metanorma/html"
  Metanorma::Html::Theme.register_themes_dir(File.expand_path("themes", __dir__))
rescue LoadError
  # metanorma-document unavailable; the theme stays inert
end
