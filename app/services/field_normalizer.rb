require "uri"

class FieldNormalizer
  class << self
    def name(value)
      return nil if value.blank?

      value.to_s.strip.downcase
    end

    def email(value)
      return nil if value.blank?

      stripped = value.to_s.strip.downcase
      return nil unless stripped.match?(URI::MailTo::EMAIL_REGEXP)

      stripped
    end

    def phone(value)
      as_received = value.to_s.strip
      return nil if as_received.blank?
      return nil if normalized_phone(as_received).blank?

      as_received
    end

    def normalized_phone(value)
      return nil if value.blank?

      normalized = PhonyRails.normalize_number(value.to_s.strip, default_country_code: "CA")
      return nil if normalized.blank?
      return nil unless PhonyRails.plausible_number?(normalized, default_country_code: "CA")

      normalized
    end

    def date_of_birth(value)
      return nil if value.blank?

      Date.iso8601(value.to_s.strip)
    rescue ArgumentError, TypeError
      nil
    end

    def sex(value)
      return :blank if value.blank?

      mapped = {
        "m" => "M",
        "f" => "F",
        "nb" => "NB",
        "u" => "U"
      }[value.to_s.strip.downcase]

      mapped || :invalid
    end

    def hin(value)
      return nil if value.blank?
      return nil if value.to_s.strip.casecmp("unknown").zero?

      value.to_s.strip
    end

    def hip(value)
      ProvinceNormalizer.normalize(value)
    end

    def postal_code(value)
      return nil if value.blank?

      value.to_s.gsub(/\s+/, "").upcase
    end

    def address_line(value)
      return nil if value.blank?

      value.to_s.strip
    end

    def city(value)
      return nil if value.blank?

      value.to_s.strip
    end
  end
end
