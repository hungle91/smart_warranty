enum CsvField {
  id('id'),
  name('name'),
  category('category'),
  room('room'),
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

const _injectionLeads = '=+-@';

/// Stops spreadsheets from running a cell as a formula.
String guardFormula(String value) =>
    value.isNotEmpty && _injectionLeads.contains(value[0]) ? "'$value" : value;

String unguardFormula(String value) =>
    value.length > 1 && value[0] == "'" && _injectionLeads.contains(value[1])
    ? value.substring(1)
    : value;
