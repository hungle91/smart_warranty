class Currency {
  const Currency(this.code, this.digits, [this.symbols = const []]);

  final String code;
  final int digits;
  final List<String> symbols;
}

const _priority = [
  'VND',
  'JPY',
  'KRW',
  'USD',
  'EUR',
  'GBP',
  'CNY',
  'THB',
  'SGD',
  'AUD',
];

const _zeroDigits =
    'BIF CLP DJF GNF ISK JPY KMF KRW PYG RWF UGX VND VUV XAF XOF XPF';

const _threeDigits = 'BHD IQD JOD KWD LYD OMR TND';

const _twoDigits =
    'AED AFN ALL AMD ANG AOA ARS AUD AWG AZN BAM BBD BDT BGN BMD BND BOB BRL '
    'BSD BTN BWP BYN BZD CAD CDF CHF CNY COP CRC CUP CVE CZK DKK DOP DZD EGP '
    'ERN ETB EUR FJD FKP GBP GEL GHS GIP GMD GTQ GYD HKD HNL HTG HUF IDR ILS '
    'INR IRR JMD KES KGS KHR KPW KYD KZT LAK LBP LKR LRD LSL MAD MDL MGA MKD '
    'MMK MNT MOP MRU MUR MVR MWK MXN MYR MZN NAD NGN NIO NOK NPR NZD PAB PEN '
    'PGK PHP PKR PLN QAR RON RSD RUB SAR SBD SCR SDG SEK SGD SHP SLE SOS SRD '
    'SSP STN SVC SYP SZL THB TJS TMT TOP TRY TTD TWD TZS UAH USD UYU UZS VES '
    'WST XCD YER ZAR ZMW ZWG';

/// Only symbols that mean one currency. `$`, `¥`, `kr`... are ambiguous and
/// resolved per locale by the receipt rules.
const _symbols = <String, List<String>>{
  'VND': ['₫', 'vnd'],
  'EUR': ['€'],
  'INR': ['₹'],
  'KRW': ['₩', '원'],
  'THB': ['฿'],
  'TRY': ['₺'],
  'RUB': ['₽'],
  'PHP': ['₱'],
  'PLN': ['zł'],
  'BRL': ['R\$'],
  'IDR': ['Rp'],
  'MYR': ['RM'],
  'CZK': ['Kč'],
  'UAH': ['₴'],
  'ILS': ['₪'],
  'NGN': ['₦'],
  'HUF': ['Ft'],
  'RON': ['lei'],
  'TWD': ['NT\$'],
  'SGD': ['S\$'],
  'AUD': ['A\$', 'AU\$'],
  'CAD': ['C\$', 'CA\$'],
  'HKD': ['HK\$'],
  'NZD': ['NZ\$'],
  'USD': ['US\$'],
  'GBP': ['£'],
  'JPY': ['円'],
};

List<String> _codes(String s) => s.split(' ');

final currencies = List<Currency>.unmodifiable([
  for (final code in _priority)
    Currency(
      code,
      _codes(_zeroDigits).contains(code) ? 0 : 2,
      _symbols[code] ?? const [],
    ),
  for (final entry in {
    for (final c in _codes(_zeroDigits)) c: 0,
    for (final c in _codes(_threeDigits)) c: 3,
    for (final c in _codes(_twoDigits)) c: 2,
  }.entries.toList()..sort((a, b) => a.key.compareTo(b.key)))
    if (!_priority.contains(entry.key))
      Currency(entry.key, entry.value, _symbols[entry.key] ?? const []),
]);

final currencyDigits = Map<String, int>.unmodifiable({
  for (final c in currencies) c.code: c.digits,
});

final currencyBySymbol = Map<String, String>.unmodifiable({
  for (final c in currencies)
    for (final s in c.symbols) s: c.code,
});

/// Upper bound of a price in minor units; keeps `SUM(price_minor)` far from int64 overflow.
const maxPriceMinor = 1000000000000;
