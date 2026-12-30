/// Countries whose civil ID the app accepts. The number of digits depends on
/// the country (API `civilCountry`, see BACKEND_REQUESTS_ROUND_3.md).
enum CivilCountry {
  kw('KW', 12),
  sa('SA', 10),
  ae('AE', 15),
  qa('QA', 11),
  bh('BH', 9),
  om('OM', 8);

  const CivilCountry(this.code, this.digits);

  final String code;
  final int digits;

  /// The country of a server code ("KW"), or null when there is none.
  static CivilCountry? fromCode(String? code) {
    for (final c in values) {
      if (c.code == code) return c;
    }
    return null;
  }
}
