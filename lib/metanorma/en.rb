# frozen_string_literal: true

require "metanorma/iso"

module Metanorma
  module En
    autoload :VERSION, "metanorma/en/version"
    autoload :Processor, "metanorma/en/processor"
    autoload :Converter, "metanorma/en/converter"
    autoload :Designation, "metanorma/en/designation"
    autoload :Cleanup, "metanorma/en/cleanup"
    autoload :Validate, "metanorma/en/validate"
    autoload :Document, "metanorma/en/document"
    autoload :Strings, "metanorma/en/strings"
    autoload :PrefaceOrder, "metanorma/en/preface_order"
    autoload :Output, "metanorma/en/output"
    autoload :Html, "metanorma/en/html"
    autoload :Pdf, "metanorma/en/pdf"

    # Resolve the autoloads that carry the load-time registrations —
    # the Asciidoctor backend, the document model and the metanorma-core
    # flavor entry — so requiring this file registers the flavour.
    def self.register!
      [Processor, Converter, Cleanup, Validate, Document].each(&:name)
    end
  end
end

Metanorma::En.register!
