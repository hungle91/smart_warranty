enum CsvField {
  id('id'),
  name('name'),
  category('category'),
  room('room'),
  responsible('responsible'),
  brand('brand'),
  model('model'),
  serial('serial'),
  barcode('barcode'),
  purchaseDate('purchase_date'),
  price('price'),
  currency('currency'),
  retailer('retailer'),
  invoiceNo('invoice_no'),
  warrantyMonths('warranty_months'),
  warrantyEnd('warranty_end'),
  status('status'),
  notes('notes');

  const CsvField(this.header);

  final String header;
}

final _formulaLead = RegExp(r"^['\t\r]*[=+\-@\t\r]");

/// A value that already starts with `'` before a formula lead is guarded too,
/// so unguarding it later gives back the original.
String guardFormula(String value) =>
    _formulaLead.hasMatch(value) ? "'$value" : value;

String unguardFormula(String value) =>
    _formulaLead.hasMatch(value) && value.startsWith("'")
    ? value.substring(1)
    : value;
