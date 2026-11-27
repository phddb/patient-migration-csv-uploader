class ProvinceNormalizer
  CODES = {
    "AB" => "AB", "ALBERTA" => "AB",
    "BC" => "BC", "BRITISH COLUMBIA" => "BC",
    "MB" => "MB", "MANITOBA" => "MB",
    "NB" => "NB", "NEW BRUNSWICK" => "NB",
    "NL" => "NL", "NEWFOUNDLAND" => "NL", "NEWFOUNDLAND AND LABRADOR" => "NL",
    "NS" => "NS", "NOVA SCOTIA" => "NS",
    "NT" => "NT", "NORTHWEST TERRITORIES" => "NT",
    "NU" => "NU", "NUNAVUT" => "NU",
    "ON" => "ON", "ONTARIO" => "ON",
    "PE" => "PE", "PEI" => "PE", "PRINCE EDWARD ISLAND" => "PE",
    "QC" => "QC", "QUEBEC" => "QC", "QUÉBEC" => "QC",
    "SK" => "SK", "SASKATCHEWAN" => "SK",
    "YT" => "YT", "YUKON" => "YT", "YUKON TERRITORY" => "YT"
  }.freeze

  def self.normalize(value)
    return nil if value.blank?

    CODES[value.to_s.strip.upcase]
  end
end
