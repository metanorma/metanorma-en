# frozen_string_literal: true

require "asciidoctor" unless defined? Asciidoctor::Converter
require "metanorma/en"
require "metanorma-core"

if defined? Metanorma::Registry
  Metanorma::Registry.instance.register(Metanorma::En::Processor)
end
