import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:smart_warranty/core/files/printing_pdf_rasterizer.dart';
import 'package:smart_warranty/features/reports/data/report_assembler.dart';
import 'package:smart_warranty/features/reports/domain/insurance_report.dart';
import 'package:smart_warranty/features/warranty/domain/warranty_status.dart';

const _golden = String.fromEnvironment('GOLDEN_FILE');
const _update = bool.fromEnvironment('UPDATE_GOLDEN');

const _strings = ReportStrings(
  title: 'Báo cáo bảo hành cho bảo hiểm',
  generated: 'Tạo ngày 15/06/2026',
  owner: 'Chủ sở hữu: Nguyễn Văn An',
  summaryItems: 'Số đồ: 4',
  summaryActive: 'Còn bảo hành: 3',
  summaryValue: 'Tổng giá trị: {amount}',
  columnItem: 'Đồ vật',
  columnBrandModel: 'Hãng / model',
  columnSerial: 'Số serial',
  columnPurchased: 'Ngày mua',
  columnPrice: 'Giá',
  columnStatus: 'Bảo hành',
  statusActive: 'Còn bảo hành',
  statusExpiringSoon: 'Sắp hết',
  statusExpired: 'Hết hạn',
  statusNone: 'Không có thông tin',
  appendix: 'Phụ lục: hóa đơn',
  receiptOf: 'Hóa đơn: {name}',
  skippedImages: '{count} ảnh không đưa vào được báo cáo này',
  footer: 'Giá do chủ sở hữu tự ghi nhận',
  page: 'Trang {page} / {total}',
);

const _rows = [
  ReportRow(
    name: 'Máy giặt Electrolux',
    brandModel: 'Electrolux EWF9024',
    serial: '••••••4321',
    purchased: '12/03/2024',
    price: '14.500.000 ₫',
    status: WarrantyStatus.active,
    statusText: 'Còn bảo hành\n12/03/2027',
  ),
  ReportRow(
    name: 'Tivi Samsung 55 inch',
    brandModel: 'Samsung UA55',
    serial: '••••••9876',
    purchased: '02/11/2023',
    price: '12.990.000 ₫',
    status: WarrantyStatus.expiringSoon,
    statusText: 'Sắp hết\n02/07/2026',
  ),
  ReportRow(
    name: 'Tủ lạnh Panasonic',
    brandModel: 'Panasonic NR-BX',
    serial: '',
    purchased: '20/05/2021',
    price: '18.200.000 ₫',
    status: WarrantyStatus.expired,
    statusText: 'Hết hạn\n20/05/2024',
  ),
  ReportRow(
    name: 'Nồi cơm điện',
    brandModel: '',
    serial: '',
    purchased: '',
    price: '',
    status: WarrantyStatus.none,
    statusText: 'Không có thông tin',
  ),
];

/// Run on a desktop or device: `printing` rasterises natively, so this cannot
/// run under plain `flutter test`.
/// Update the reference with `--dart-define=UPDATE_GOLDEN=true`.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('page 1 of the insurance report (vi) matches the golden', (
    tester,
  ) async {
    await initializeDateFormatting('vi');
    Future<Uint8List> font(String name) async =>
        (await rootBundle.load('assets/fonts/$name')).buffer.asUint8List();
    final assembler = ReportAssembler(
      fonts: ReportFonts(
        regular: await font('BeVietnamPro-Regular.ttf'),
        bold: await font('BeVietnamPro-Bold.ttf'),
      ),
      strings: _strings,
      headerLines: [_strings.generated, _strings.owner],
      summaryLines: const [
        'Số đồ: 4',
        'Còn bảo hành: 3',
        'Tổng giá trị: 45.690.000 ₫',
      ],
      includePhotos: false,
      includeReceipts: false,
    );
    _rows.forEach(assembler.add);
    final pdf = await assembler.build();
    final png = await const PrintingPdfRasterizer().firstPage(pdf, dpi: 80);
    expect(png, isNotNull);

    if (_update) {
      File(_golden).writeAsBytesSync(png!);
      return;
    }
    final expected = img.decodePng(File(_golden).readAsBytesSync())!;
    final actual = img.decodePng(png!)!;
    expect([actual.width, actual.height], [expected.width, expected.height]);
    var diff = 0;
    for (final p in actual) {
      final e = expected.getPixel(p.x, p.y);
      diff +=
          (p.r - e.r).abs().toInt() +
          (p.g - e.g).abs().toInt() +
          (p.b - e.b).abs().toInt();
    }
    final mean = diff / (actual.width * actual.height * 3 * 255);
    expect(mean, lessThan(0.005), reason: 'page 1 differs from the golden');
  });
}
