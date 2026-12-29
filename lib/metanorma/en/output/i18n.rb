# frozen_string_literal: true

require "metanorma-iso"
require "metanorma/iso/i18n"

module Metanorma
  module En
    module Output
      # EN localization: English, French and German over the ISO strings
      # the shared engine loads. The three are the official languages of
      # CEN and CENELEC; the strings live in
      # +lib/metanorma/en/i18n/<lang>.yaml+ ({Metanorma::En::Strings}).
      class I18n < Metanorma::Iso::I18n
        # Named en_load_file so that child flavours cannot inherit it and
        # override it (the ISO convention).
        def en_load_file(fname)
          f = File.join(Metanorma::En::Strings::DIR, fname)
          File.exist?(f) ? YAML.load_file(f) : {}
        end

        # The flavour's dictionary for the document language merged over
        # the ISO pack; languages the flavour does not carry read English.
        def load_yaml1(lang, script)
          y = document_strings("#{yaml_lang(lang, script)}.yaml")
          y.empty? and return document_strings("en.yaml").deep_merge(super)
          super.deep_merge(y)
        end

        # The document strings of a file: the HTML page furniture's labels
        # (+html_ui+) are the HTML renderer's — they are not document
        # strings and do not reach the presentation XML's
        # localized-strings.
        def document_strings(fname)
          (en_load_file(fname) || {}).except(Metanorma::En::Strings::HTML_UI)
        end
      end
    end
  end
end
