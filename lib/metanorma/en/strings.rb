# frozen_string_literal: true

require "yaml"

module Metanorma
  module En
    # The flavour's document strings: one file per official CEN/CENELEC
    # language under +lib/metanorma/en/i18n+ (+en.yaml+, +fr.yaml+,
    # +de.yaml+). English, French and German are the three official
    # languages of CEN and CENELEC (CEN-CENELEC Internal Regulations
    # Part 2 §8.1.1).
    module Strings
      DIR = File.expand_path("i18n", __dir__)
      LANGUAGES = %w(en fr de).freeze
      DEFAULT_LANGUAGE = "en"
      # The section of the HTML page furniture's labels: the HTML
      # renderer's, not a document string (the presentation converter does
      # not write it into the presentation XML's localized-strings).
      HTML_UI = "html_ui"

      MONTHS = {
        "en" => %w(January February March April May June July August
                   September October November December),
        "fr" => %w(janvier février mars avril mai juin juillet août
                   septembre octobre novembre décembre),
        "de" => %w(Januar Februar März April Mai Juni Juli August
                   September Oktober November Dezember),
      }.freeze

      module_function

      # @return [String] the path of a language's strings.
      def path(language)
        File.join(DIR, "#{language}.yaml")
      end

      # @return [Hash] the strings of a language; any other language reads
      #   the English ones.
      def load(language)
        language = language.to_s
        name = LANGUAGES.include?(language) ? language : DEFAULT_LANGUAGE
        @cache ||= {}
        @cache[name] ||= YAML.load_file(path(name))
      end

      # @return [Hash{String => String}] the localized deliverable family
      #   labels (+doctype_dict+).
      def doctype_dict(language)
        dict = load(language)["doctype_dict"]
        dict.is_a?(Hash) ? dict : {}
      end

      # @return [String] "May 2026" for an ISO date, in the given language.
      def month_year(date, language = DEFAULT_LANGUAGE)
        return nil if date.to_s.strip.empty?

        m = /\A(\d{4})-(\d{1,2})/.match(date.to_s.strip)
        return date.to_s unless m

        names = MONTHS[language.to_s] || MONTHS[DEFAULT_LANGUAGE]
        "#{names[m[2].to_i - 1]} #{m[1]}"
      end

      # Resolve a template string's +%{key}+ placeholders against a hash.
      def interpolate(template, values)
        return template unless template.is_a?(String)

        template % values
      rescue KeyError
        template
      end
    end
  end
end
