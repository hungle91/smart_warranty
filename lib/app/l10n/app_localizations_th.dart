// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'หน้าแรก';

  @override
  String get homeEmpty => 'ยังไม่มีรายการสิ่งของ';

  @override
  String get settingsTitle => 'การตั้งค่า';

  @override
  String get categoriesAndRooms => 'หมวดหมู่และห้อง';

  @override
  String get categoriesTab => 'หมวดหมู่';

  @override
  String get roomsTab => 'ห้อง';

  @override
  String get unnamedItem => 'ไม่มีชื่อ';

  @override
  String get uncategorized => 'ไม่มีหมวดหมู่';

  @override
  String get createNew => 'สร้างใหม่';

  @override
  String get searchHint => 'ค้นหา';

  @override
  String get noResults => 'ไม่พบรายการที่ตรงกัน';

  @override
  String get actionRename => 'เปลี่ยนชื่อ';

  @override
  String get actionHide => 'ซ่อน';

  @override
  String get actionUnhide => 'แสดง';

  @override
  String get actionDelete => 'ลบ';

  @override
  String get actionCancel => 'ยกเลิก';

  @override
  String get actionSave => 'บันทึก';

  @override
  String get hiddenBadge => 'ซ่อนอยู่';

  @override
  String get newCategoryTitle => 'หมวดหมู่ใหม่';

  @override
  String get newRoomTitle => 'ห้องใหม่';

  @override
  String get renameTitle => 'เปลี่ยนชื่อ';

  @override
  String get nameLabel => 'ชื่อ';

  @override
  String get errNameRequired => 'กรุณากรอกชื่อ';

  @override
  String get errNameTooLong => 'ชื่อต้องไม่เกิน 40 ตัวอักษร';

  @override
  String get errNameDuplicate => 'ชื่อนี้ถูกใช้แล้ว';

  @override
  String get errGeneric => 'เกิดข้อผิดพลาด โปรดลองอีกครั้ง';

  @override
  String deleteTitle(String name) {
    return 'ลบ \"$name\" หรือไม่';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'รายการสิ่งของ $count รายการจะย้ายไปที่ \"ไม่มีหมวดหมู่\"',
      one: 'รายการสิ่งของ 1 รายการจะย้ายไปที่ \"ไม่มีหมวดหมู่\"',
      zero: 'ไม่มีรายการสิ่งของที่ได้รับผลกระทบ',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'โทรทัศน์';

  @override
  String get catMobile => 'โทรศัพท์';

  @override
  String get catLaptop => 'คอมพิวเตอร์';

  @override
  String get catAirConditioner => 'เครื่องปรับอากาศ';

  @override
  String get catWashingMachine => 'เครื่องซักผ้า';

  @override
  String get catRefrigerator => 'ตู้เย็น';

  @override
  String get catWaterPurifier => 'เครื่องกรองน้ำ';

  @override
  String get catVehicle => 'ยานพาหนะ';

  @override
  String get catElectrical => 'เครื่องใช้ไฟฟ้า / อินเวอร์เตอร์';

  @override
  String get catFurniture => 'เฟอร์นิเจอร์';

  @override
  String get catTools => 'เครื่องมือ';

  @override
  String get catJewelry => 'เครื่องประดับ';

  @override
  String get catOther => 'อื่นๆ';

  @override
  String get roomLiving => 'ห้องนั่งเล่น';

  @override
  String get roomBedroom => 'ห้องนอน';

  @override
  String get roomKitchen => 'ห้องครัว';

  @override
  String get roomBathroom => 'ห้องน้ำ';

  @override
  String get roomOffice => 'ห้องทำงานที่บ้าน';

  @override
  String get roomGarage => 'โรงรถ';

  @override
  String get roomBalcony => 'ระเบียง';

  @override
  String get itemFormNewTitle => 'เพิ่มรายการสิ่งของ';

  @override
  String get itemFormEditTitle => 'แก้ไขรายการสิ่งของ';

  @override
  String get closeTooltip => 'ปิด';

  @override
  String get fieldName => 'ชื่อสิ่งของ';

  @override
  String get requiredMark => 'จำเป็น';

  @override
  String get fieldCategory => 'หมวดหมู่';

  @override
  String get fieldRoom => 'ห้อง';

  @override
  String get sectionPurchase => 'การซื้อ';

  @override
  String get fieldPurchaseDate => 'วันที่ซื้อ';

  @override
  String get fieldPrice => 'ราคา';

  @override
  String get fieldCurrency => 'สกุลเงิน';

  @override
  String get fieldRetailer => 'ร้านค้า';

  @override
  String get sectionWarranty => 'การรับประกัน';

  @override
  String get modeMonths => 'จำนวนเดือน';

  @override
  String get modeUntil => 'วันหมดอายุ';

  @override
  String get fieldMonths => 'จำนวนเดือน';

  @override
  String get monthsSuffix => 'เดือน';

  @override
  String get fieldExpiryDate => 'การรับประกันหมดอายุวันที่';

  @override
  String warrantyExpires(String date) {
    return 'หมดอายุ: $date';
  }

  @override
  String get sectionProduct => 'รายละเอียดสินค้า';

  @override
  String get fieldBrand => 'ยี่ห้อ';

  @override
  String get fieldModel => 'รุ่น';

  @override
  String get fieldSerial => 'หมายเลขซีเรียล';

  @override
  String get fieldBarcode => 'บาร์โค้ด';

  @override
  String get fieldInvoiceNo => 'เลขที่ใบเสร็จ';

  @override
  String get fieldNotes => 'บันทึก';

  @override
  String get clearDate => 'ล้างวันที่';

  @override
  String get errItemNameTooLong => 'ชื่อต้องไม่เกิน 160 ตัวอักษร';

  @override
  String get errPurchaseInFuture => 'วันที่ซื้อต้องไม่เป็นวันในอนาคต';

  @override
  String get errNeedPurchaseDate => 'ต้องระบุวันที่ซื้อเพื่อคำนวณวันหมดอายุ';

  @override
  String get errEndBeforePurchase => 'วันหมดอายุต้องไม่อยู่ก่อนวันที่ซื้อ';

  @override
  String get errPriceNegative => 'ราคาต้องไม่เป็นค่าติดลบ';

  @override
  String get errPriceInvalid => 'กรุณากรอกจำนวนเงินที่ถูกต้อง';

  @override
  String get errMonthsRange => 'กรอกตั้งแต่ 0 ถึง 600 เดือน';

  @override
  String errFieldTooLong(int max) {
    return 'ยาวเกินไป (สูงสุด $max ตัวอักษร)';
  }

  @override
  String get discardTitle => 'ละทิ้งการเปลี่ยนแปลงหรือไม่';

  @override
  String get discardKeepEditing => 'แก้ไขต่อ';

  @override
  String get discardConfirm => 'ละทิ้ง';

  @override
  String get draftFoundTitle => 'คุณมีฉบับร่างที่ยังไม่ได้บันทึก';

  @override
  String get draftRestore => 'กู้คืน';

  @override
  String get saveErrNotFound => 'ไม่พบรายการสิ่งของนี้แล้ว';

  @override
  String get saveErrStale =>
      'รายการสิ่งของนี้ถูกเปลี่ยนแปลงจากที่อื่น กรุณาย้อนกลับแล้วเปิดใหม่อีกครั้ง';

  @override
  String get saveErrCrypto => 'ไม่สามารถป้องกันหรืออ่านข้อมูลที่เข้ารหัสได้';

  @override
  String get saveErrStorage => 'พื้นที่จัดเก็บไม่เพียงพอ';

  @override
  String get loadErrCrypto =>
      'ไม่สามารถอ่านข้อมูลที่เข้ารหัสได้ กรุณากู้คืนจากข้อมูลสำรอง';

  @override
  String get loadErrNotFound => 'ไม่พบรายการสิ่งของ';

  @override
  String get navReminders => 'การเตือน';

  @override
  String get navReports => 'รายงาน';

  @override
  String get emptyHomeTitle => 'เริ่มจากสิ่งของที่แพงที่สุดของคุณ';

  @override
  String get emptyHomeBody =>
      'เพิ่มรายการสิ่งของชิ้นแรก แล้ว Smart Warranty จะติดตามการรับประกันและเตือนคุณก่อนหมดอายุ';

  @override
  String get emptyHomeAction => 'เพิ่มรายการสิ่งของ';

  @override
  String get homeGreetingMorning => 'สวัสดีตอนเช้า';

  @override
  String get homeGreetingNoon => 'สวัสดีตอนเที่ยง';

  @override
  String get homeGreetingAfternoon => 'สวัสดีตอนบ่าย';

  @override
  String get homeGreetingEvening => 'สวัสดีตอนเย็น';

  @override
  String homeDate(String weekday, String date) {
    return '$weekday, $date';
  }

  @override
  String get quickAddTitle => 'เพิ่มรายการสิ่งของ';

  @override
  String get quickAddScanReceipt => 'สแกนใบเสร็จ';

  @override
  String get quickAddScanReceiptHint => 'กรอกชื่อ วันที่ และราคาให้อัตโนมัติ';

  @override
  String get quickAddManual => 'กรอกเอง';

  @override
  String quickAddOcrLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เดือนนี้เหลือสแกนฟรี $count ครั้ง',
      one: 'เดือนนี้เหลือสแกนฟรี 1 ครั้ง',
    );
    return '$_temp0';
  }

  @override
  String get quickAddOcrNone => 'เดือนนี้ไม่เหลือสิทธิ์สแกนฟรีแล้ว';

  @override
  String quickAddOcrBadge(int count) {
    return 'เหลือ $count ครั้ง';
  }

  @override
  String get quickAddManualHint => 'พิมพ์แค่ชื่อ';

  @override
  String get quickAddPickPhoto => 'รูปภาพ';

  @override
  String get quickAddPickPdf => 'PDF';

  @override
  String get quickAddPickNoOcr => 'ไฟล์จะถูกแนบไว้ ไม่อ่านอัตโนมัติ';

  @override
  String get receiptTip => 'วางใบเสร็จบนพื้นผิวสีเข้มในที่ที่มีแสงสว่างเพียงพอ';

  @override
  String get cameraPrimerBody =>
      'อนุญาตให้เข้าถึงกล้องเพื่อถ่ายใบเสร็จหรือไม่ รูปภาพจะอยู่บนอุปกรณ์ของคุณเท่านั้น';

  @override
  String get cameraDeniedBody =>
      'ยังไม่ได้รับอนุญาตให้ใช้กล้อง คุณยังเลือกรูปภาพที่มีอยู่ได้';

  @override
  String get cameraBlockedBody =>
      'การเข้าถึงกล้องถูกปิดอยู่ เปิดได้ในการตั้งค่าระบบ หรือเลือกรูปภาพที่มีอยู่';

  @override
  String get cameraAllow => 'อนุญาต';

  @override
  String get cameraChoosePhoto => 'เลือกรูปภาพ';

  @override
  String get openSettings => 'เปิดการตั้งค่า';

  @override
  String get actionClose => 'ปิด';

  @override
  String get fabAddItem => 'เพิ่มรายการสิ่งของ';

  @override
  String itemDeleted(String name) {
    return 'ลบ $name แล้ว';
  }

  @override
  String get actionUndo => 'เลิกทำ';

  @override
  String get actionRestore => 'กู้คืน';

  @override
  String get recentlyDeletedTitle => 'ลบล่าสุด';

  @override
  String get recentlyDeletedEmpty => 'ไม่มีรายการที่ลบ';

  @override
  String get recentlyDeletedNote =>
      'รายการสิ่งของที่ลบจะถูกเก็บไว้ 30 วัน คุณจึงกู้คืนได้';

  @override
  String deletedMeta(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เหลือ $count วัน',
      one: 'เหลือ 1 วัน',
    );
    return 'ลบเมื่อ $date · $_temp0';
  }

  @override
  String itemRestored(String name) {
    return 'กู้คืน $name แล้ว';
  }

  @override
  String restoreItemSemantics(String name) {
    return 'กู้คืน $name';
  }

  @override
  String get actionEdit => 'แก้ไข';

  @override
  String menuActionsFor(String name) {
    return 'การดำเนินการสำหรับ $name';
  }

  @override
  String get menuActions => 'การดำเนินการ';

  @override
  String get statusActive => 'อยู่ในประกัน';

  @override
  String get statusExpiringSoon => 'ใกล้หมดประกัน';

  @override
  String get statusExpired => 'หมดประกัน';

  @override
  String get statusNone => 'ไม่มีข้อมูลการรับประกัน';

  @override
  String get remainingLastDay => 'วันนี้เป็นวันสุดท้ายของการรับประกัน';

  @override
  String get expiredYesterday => 'หมดประกันเมื่อวาน';

  @override
  String get warrantyNoInfo => 'ยังไม่มีข้อมูลการรับประกัน';

  @override
  String unitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วัน',
      one: '1 วัน',
    );
    return '$_temp0';
  }

  @override
  String unitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count เดือน',
      one: '1 เดือน',
    );
    return '$_temp0';
  }

  @override
  String unitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ปี',
      one: '1 ปี',
    );
    return '$_temp0';
  }

  @override
  String remainingLeft(String text) {
    return 'เหลือ $text';
  }

  @override
  String expiredAgo(String text) {
    return 'หมดประกันมาแล้ว $text';
  }

  @override
  String get attachStripLabel => 'ไฟล์แนบ';

  @override
  String get attachAddPhoto => 'รูปภาพ';

  @override
  String get attachAddReceipt => 'ใบเสร็จ';

  @override
  String get attachSheetTitle => 'เพิ่มไฟล์';

  @override
  String get attachKindHeading => 'ประเภทไฟล์';

  @override
  String get kindPhoto => 'รูปภาพ';

  @override
  String get kindReceipt => 'ใบเสร็จ';

  @override
  String get kindWarrantyCard => 'บัตรรับประกัน';

  @override
  String get kindManual => 'คู่มือ';

  @override
  String get kindServiceBill => 'ใบแจ้งค่าบริการ';

  @override
  String get kindOther => 'อื่นๆ';

  @override
  String get attachSourceCamera => 'ถ่ายรูป';

  @override
  String get attachSourceGallery => 'เลือกรูปภาพ';

  @override
  String get attachSourcePdf => 'เลือกไฟล์ PDF';

  @override
  String get attachRemove => 'ลบไฟล์';

  @override
  String get attachProcessing => 'กำลังประมวลผลไฟล์';

  @override
  String get actionProcessing => 'กำลังประมวลผล';

  @override
  String get attachErrStorageFull =>
      'พื้นที่จัดเก็บเต็ม กรุณาเพิ่มพื้นที่ว่างแล้วลองอีกครั้ง';

  @override
  String get attachErrTooLarge => 'ไฟล์นี้ใหญ่เกินไป (สูงสุด 25 MB)';

  @override
  String get attachErrUnsupported => 'รองรับเฉพาะไฟล์ JPEG, PNG, WebP และ PDF';

  @override
  String get attachErrCorrupt => 'ไม่สามารถอ่านไฟล์นี้ได้';

  @override
  String get attachErrNotFound => 'ไม่พบไฟล์';

  @override
  String attachPartialFail(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'บันทึกรายการสิ่งของแล้ว แต่แนบไฟล์ไม่สำเร็จ $count ไฟล์',
      one: 'บันทึกรายการสิ่งของแล้ว แต่แนบไฟล์ไม่สำเร็จ 1 ไฟล์',
    );
    return '$_temp0';
  }

  @override
  String get actionDuplicate => 'ทำสำเนา';

  @override
  String get actionShareInfo => 'แชร์ข้อมูล';

  @override
  String savedNamed(String name) {
    return 'บันทึก $name แล้ว';
  }

  @override
  String get itemDuplicated => 'ทำสำเนารายการสิ่งของแล้ว';

  @override
  String get openInvoice => 'เปิดใบเสร็จ';

  @override
  String get addWarrantyInfo => 'เพิ่มการรับประกัน';

  @override
  String get detailSectionProduct => 'สินค้า';

  @override
  String get serialShow => 'แสดง';

  @override
  String get serialHide => 'ซ่อน';

  @override
  String get serialCopy => 'คัดลอก';

  @override
  String get serialCopied => 'คัดลอกหมายเลขซีเรียลแล้ว';

  @override
  String itemCopyName(String name) {
    return '$name (สำเนา)';
  }

  @override
  String attachGridTitle(int count) {
    return 'รูปภาพและเอกสาร ($count)';
  }

  @override
  String get viewerActionShare => 'แชร์';

  @override
  String get viewerActionChangeKind => 'เปลี่ยนประเภท';

  @override
  String get viewerChangeKindTitle => 'เปลี่ยนประเภทไฟล์';

  @override
  String get viewerEncryptedNote =>
      'ไฟล์ถูกเข้ารหัสบนอุปกรณ์นี้ เมื่อแชร์ จะส่งสำเนาที่ถอดรหัสแล้ว';

  @override
  String viewerCounter(int index, int total, String name) {
    return '$index/$total · $name';
  }

  @override
  String viewerPdfPageOpen(int page) {
    return 'หน้า $page';
  }

  @override
  String viewerPdfPageOf(int page, int total) {
    return 'หน้า $page/$total';
  }

  @override
  String viewerPdfPageSemantics(int page, int total) {
    return 'หน้า $page จาก $total';
  }

  @override
  String viewerPdfTruncated(int count) {
    return 'แสดงเฉพาะ $count หน้าแรก';
  }

  @override
  String viewerPageSemantics(String kind, String name, int index, int total) {
    return '$kind, $name, ไฟล์ที่ $index จาก $total';
  }

  @override
  String get homeSearchHint => 'ค้นหาสิ่งของ ยี่ห้อ ซีเรียล…';

  @override
  String get clearSearch => 'ล้างการค้นหา';

  @override
  String get filterAll => 'ทั้งหมด';

  @override
  String get sortLabel => 'เรียงลำดับ';

  @override
  String get sortExpiry => 'ใกล้หมดประกันก่อน';

  @override
  String get sortName => 'ชื่อ';

  @override
  String get sortPurchaseDate => 'วันที่ซื้อ';

  @override
  String get sortPrice => 'ราคา';

  @override
  String get noMatchesTitle => 'ไม่พบรายการสิ่งของ';

  @override
  String get clearFilters => 'ล้างตัวกรอง';

  @override
  String get settingsExpiringTitle => 'เกณฑ์ของ \"ใกล้หมดประกัน\"';

  @override
  String get settingsExpiringHint =>
      'สิ่งของที่หมดประกันภายในจำนวนวันนี้จะนับเป็นใกล้หมดประกัน';

  @override
  String get attentionTitle => 'ควรตรวจสอบ';

  @override
  String get overviewSubtitle => 'การรับประกันทั้งหมดของคุณในที่เดียว';

  @override
  String get ringCaption => 'ในประกัน';

  @override
  String overviewRingSemantics(
    int percent,
    int inWarranty,
    int tracked,
    int active,
    int soon,
    int expired,
  ) {
    return '$percent% ของรายการที่มีวันหมดอยู่ในประกัน, $inWarranty จาก $tracked: $active ยังอีกนาน, $soon ใกล้หมด, $expired หมดแล้ว';
  }

  @override
  String overviewScope(int inWarranty, int tracked) {
    return '$inWarranty จาก $tracked รายการที่มีวันหมดอยู่ในประกัน';
  }

  @override
  String get overviewLegendActive => 'ยังอีกนาน';

  @override
  String overviewRowSemantics(String status, int count) {
    return '$status: $count แตะเพื่อกรอง';
  }

  @override
  String daysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count วัน',
      one: '1 วัน',
    );
    return '$_temp0';
  }

  @override
  String tileItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการ',
      one: '1 รายการ',
    );
    return '$_temp0';
  }

  @override
  String get reportsTotalTitle => 'มูลค่ารวมของที่ซื้อ';

  @override
  String get reportsAddPrice => 'เพิ่มราคาซื้อเพื่อดูมูลค่ารวม';

  @override
  String reportsActive(int count) {
    return 'อยู่ในประกัน $count รายการ';
  }

  @override
  String get reportsTimelineTitle => 'การรับประกันที่หมดใน 12 เดือนข้างหน้า';

  @override
  String reportsTimelinePeak(String month, int count) {
    return 'สูงสุด: $month, $count รายการ';
  }

  @override
  String get reportsTimelineNone =>
      'ไม่มีการรับประกันที่หมดใน 12 เดือนข้างหน้า';

  @override
  String get reportsMonthAxisPattern => 'MMM';

  @override
  String get reportsChartSemantics =>
      'แผนภูมิแท่งแสดงการหมดประกันใน 12 เดือนข้างหน้า ตารางด้านล่างแสดงทุกเดือน';

  @override
  String get reportsTableToggle => 'ดูเป็นตาราง';

  @override
  String get reportsTableMonth => 'เดือน';

  @override
  String get reportsTableCount => 'รายการที่หมดประกัน';

  @override
  String reportsMonthItems(String month, int count) {
    return '$month: $count รายการ';
  }

  @override
  String get reportsBreakdownTitle => 'ตามห้อง';

  @override
  String get benefitBreakdown => 'การแบ่งมูลค่าตามห้องและหมวดหมู่';

  @override
  String get reportsBreakdownByCategory => 'ตามหมวดหมู่';

  @override
  String get reportsNoRoom => 'ไม่มีห้อง';

  @override
  String reportsBreakdownRest(int count) {
    return 'อื่นๆ ($count)';
  }

  @override
  String reportsBreakdownOtherCurrency(String items) {
    return 'ไม่รวม $items ที่เป็นสกุลเงินอื่น';
  }

  @override
  String get reportsBreakdownLocked => 'ดูมูลค่าของแต่ละห้องด้วย Premium';

  @override
  String reportsBreakdownRow(String name, String amount, String items) {
    return '$name: $amount, $items';
  }

  @override
  String get reportsExportPdf => 'ส่งออกรายงาน PDF สำหรับประกันภัย';

  @override
  String get reportPdfTitle => 'รายงานการรับประกันสำหรับประกันภัย';

  @override
  String reportPdfGenerated(String date) {
    return 'สร้างเมื่อ $date';
  }

  @override
  String reportPdfOwner(String name) {
    return 'เจ้าของ: $name';
  }

  @override
  String reportPdfSummaryItems(String count) {
    return 'รายการสิ่งของ: $count';
  }

  @override
  String reportPdfSummaryActive(String count) {
    return 'อยู่ในประกัน: $count';
  }

  @override
  String reportPdfSummaryValue(String amount) {
    return 'มูลค่ารวม: $amount';
  }

  @override
  String get reportPdfColumnItem => 'รายการ';

  @override
  String get reportPdfColumnBrandModel => 'ยี่ห้อ / รุ่น';

  @override
  String get reportPdfColumnSerial => 'ซีเรียล';

  @override
  String get reportPdfColumnPurchased => 'วันที่ซื้อ';

  @override
  String get reportPdfColumnPrice => 'ราคา';

  @override
  String get reportPdfColumnStatus => 'การรับประกัน';

  @override
  String get reportPdfAppendix => 'ภาคผนวก: ใบเสร็จ';

  @override
  String reportPdfReceiptOf(String name) {
    return 'ใบเสร็จ: $name';
  }

  @override
  String reportPdfSkippedImages(String count) {
    return 'ไม่สามารถรวมรูปภาพ $count รูปในรายงานนี้ได้';
  }

  @override
  String get reportPdfFooter => 'ราคาตามที่เจ้าของบันทึกไว้';

  @override
  String reportPdfPage(String page, String total) {
    return 'หน้า $page / $total';
  }

  @override
  String get reportExportTitle => 'รายงาน PDF สำหรับประกันภัย';

  @override
  String get reportScopeTitle => 'สิ่งที่จะรวมไว้';

  @override
  String get reportScopeStatus => 'สถานะ';

  @override
  String get reportScopePick => 'เลือก…';

  @override
  String get reportOptPhotos => 'รวมรูปภาพสิ่งของ';

  @override
  String get reportOptReceipts => 'รวมใบเสร็จในภาคผนวก';

  @override
  String get reportOptMask => 'ซ่อนหมายเลขซีเรียล';

  @override
  String get reportOptMaskHint => 'แสดงเฉพาะ 4 ตัวอักษรสุดท้าย';

  @override
  String get reportOptOwner => 'ชื่อเจ้าของ (ไม่บังคับ)';

  @override
  String get reportPreviewTitle => 'ตัวอย่างหน้า 1';

  @override
  String get reportPreviewEmpty => 'ไม่มีรายการสิ่งของในขอบเขตนี้';

  @override
  String get reportPreviewFailed => 'ไม่สามารถแสดงตัวอย่างได้';

  @override
  String get reportExportAction => 'ส่งออกและแชร์';

  @override
  String reportGenerating(int done, int total) {
    return 'กำลังสร้าง PDF… $done/$total รายการ';
  }

  @override
  String get reportFontJapanese => 'ภาษาญี่ปุ่น';

  @override
  String get reportFontKorean => 'ภาษาเกาหลี';

  @override
  String get reportFontChineseSimplified => 'ภาษาจีนตัวย่อ';

  @override
  String get reportFontChineseTraditional => 'ภาษาจีนตัวเต็ม';

  @override
  String get reportFontNeededTitle => 'ดาวน์โหลดฟอนต์ไหม';

  @override
  String reportFontNeededBody(String fonts, String size) {
    return 'รายงานนี้ต้องใช้ฟอนต์$fonts ($size) เพื่อแสดงข้อความ ฟอนต์จะดาวน์โหลดเพียงครั้งเดียวและเก็บไว้ในอุปกรณ์นี้';
  }

  @override
  String get reportFontDownload => 'ดาวน์โหลด';

  @override
  String reportFontDownloading(int percent) {
    return 'กำลังดาวน์โหลดฟอนต์… $percent%';
  }

  @override
  String get reportFontFailedTitle => 'ดาวน์โหลดฟอนต์ไม่สำเร็จ';

  @override
  String get reportFontFailedBody =>
      'คุณส่งออกได้เลย แต่อักขระบางตัวอาจแสดงเป็นกล่องสี่เหลี่ยม';

  @override
  String get reportFontExportAnyway => 'ส่งออกต่อไป';

  @override
  String reportFontPreviewNote(String fonts, String size) {
    return 'ฟอนต์$fonts ($size) จะถูกดาวน์โหลดเมื่อคุณส่งออก';
  }

  @override
  String reportSkippedSnack(int count) {
    return 'ไม่สามารถรวมรูปภาพ $count รูปในรายงานได้';
  }

  @override
  String get reportExportFailed => 'ไม่สามารถสร้าง PDF ได้';

  @override
  String get notifChannelWarranty => 'การเตือนการรับประกัน';

  @override
  String get notifChannelMaintenance => 'การบำรุงรักษา';

  @override
  String get notifChannelCustom => 'การเตือนที่กำหนดเอง';

  @override
  String get notifTitleLastDay => 'วันนี้เป็นวันสุดท้ายของการรับประกัน';

  @override
  String notifTitleDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'เหลือการรับประกัน $days วัน',
      one: 'เหลือการรับประกัน 1 วัน',
    );
    return '$_temp0';
  }

  @override
  String get notifTitleSoon => 'การรับประกันใกล้หมดอายุ';

  @override
  String notifBodyLastDay(String item) {
    return '$item: ตรวจสอบวันนี้';
  }

  @override
  String notifBodyCheck(String item) {
    return '$item: ตรวจสอบและเคลมประกันหากจำเป็น';
  }

  @override
  String notifBodySoon(String item, String date, int days) {
    return '$item: การรับประกันหมดอายุวันที่ $date (เหลือ $days วัน) ตรวจสอบก่อนถึงวันนั้นไหม';
  }

  @override
  String notifGroupTitle(int count) {
    return 'การรับประกัน $count รายการใกล้หมดอายุ';
  }

  @override
  String notifGroupLineToday(String item) {
    return '$item: วันนี้';
  }

  @override
  String notifGroupLineDays(String item, int days) {
    return '$item: เหลือ $days วัน';
  }

  @override
  String get notifHiddenTitle => 'Smart Warranty';

  @override
  String get notifHiddenBody => 'มีการรับประกันใกล้หมดอายุ เปิดแอปเพื่อดู';

  @override
  String get notifGroupHiddenBody => 'เปิดแอปเพื่อดู';

  @override
  String get notifActionView => 'ดู';

  @override
  String get notifActionSnoozeSevenDays => 'เลื่อน 7 วัน';

  @override
  String get notifActionSnoozeToLastDay => 'เลื่อนไปวันสุดท้าย';

  @override
  String get notifActionDone => 'เสร็จแล้ว';

  @override
  String get notifActionMute => 'หยุดเตือน';

  @override
  String remSegUpcoming(int count) {
    return 'ที่จะถึง ($count)';
  }

  @override
  String remSegOverdue(int count) {
    return 'เกินกำหนด ($count)';
  }

  @override
  String get remSegDone => 'เสร็จแล้ว';

  @override
  String get remGroupToday => 'วันนี้';

  @override
  String get remGroupThisWeek => 'สัปดาห์นี้';

  @override
  String get remGroupThisMonth => 'เดือนนี้';

  @override
  String get remGroupLater => 'ภายหลัง';

  @override
  String remNextDates(String dates) {
    return 'การเตือนครั้งต่อ ๆ ไป: $dates';
  }

  @override
  String remExpiresOn(String date) {
    return 'หมดอายุ $date';
  }

  @override
  String remNextAt(String date, String time) {
    return 'การเตือนครั้งถัดไป: $date $time';
  }

  @override
  String remLastAt(String date, String time) {
    return 'เตือนแล้ว: $date $time';
  }

  @override
  String remDoneMilestoneSnack(String milestone) {
    return 'ทำเครื่องหมายว่าเสร็จแล้ว ($milestone)';
  }

  @override
  String get remActionDone => 'เสร็จแล้ว';

  @override
  String get remDoneSnack => 'ทำเครื่องหมายว่าเสร็จแล้ว';

  @override
  String get remSnoozedSevenDays => 'เลื่อนไป 7 วันแล้ว';

  @override
  String get remSnoozedToLastDay => 'เลื่อนไปวันสุดท้ายแล้ว';

  @override
  String get remEmptyUpcoming => 'ยังไม่มีการเตือนที่จะถึง';

  @override
  String get remEmptyUpcomingBody =>
      'การเตือนประกันและที่คุณสร้างเองจะแสดงที่นี่';

  @override
  String get remEmptyOverdue => 'ไม่มีการเตือนที่เกินกำหนด';

  @override
  String get remEmptyOverdueBody =>
      'การเตือนที่เกินกำหนดและยังไม่เสร็จจะแสดงที่นี่';

  @override
  String get remEmptyDone => 'ยังไม่มีการเตือนที่เสร็จแล้ว';

  @override
  String get remEmptyDoneBody =>
      'การเตือนที่คุณทำเครื่องหมายว่าเสร็จจะแสดงที่นี่';

  @override
  String remBadgeLabel(int count) {
    return 'มี $count การเตือนที่ควรตรวจสอบ';
  }

  @override
  String get setRemSection => 'การเตือน';

  @override
  String get setRemEnabled => 'การเตือนการรับประกัน';

  @override
  String get setRemOffsets => 'จำนวนวันเตือนเริ่มต้น';

  @override
  String get setRemTime => 'เวลาเตือน';

  @override
  String remOffsetsValue(String days) {
    return 'ล่วงหน้า $days วัน';
  }

  @override
  String get remOffsetsSheetHint =>
      'เลือกว่าจะให้เตือนก่อนการรับประกันสิ้นสุดเมื่อใด';

  @override
  String get remOffsetOnDay => 'ในวันสุดท้าย';

  @override
  String get remOffsetsUseDefault => 'ใช้ค่าเริ่มต้น';

  @override
  String get remOffsetsNeedOne => 'เลือกอย่างน้อยหนึ่งรายการ';

  @override
  String get formRemSection => 'การเตือน';

  @override
  String get formRemSwitch => 'เตือนฉันเกี่ยวกับการรับประกันนี้';

  @override
  String formRemOffsets(String value) {
    return 'เตือนล่วงหน้า: $value วัน';
  }

  @override
  String detailRemRow(int count) {
    return 'การเตือน (ที่จะถึง $count รายการ)';
  }

  @override
  String get detailRemOff => 'การเตือนการรับประกัน: ปิด';

  @override
  String get remBannerOff => 'การแจ้งเตือนปิดอยู่';

  @override
  String get remBannerEnable => 'เปิด';

  @override
  String get primerTitle => 'รับการเตือนทันเวลา';

  @override
  String get primerBody =>
      'Smart Warranty แจ้งเตือนคุณก่อนการรับประกันสิ้นสุดได้ การเตือนจะอยู่บนอุปกรณ์นี้เท่านั้น';

  @override
  String get primerBodyReminder =>
      'Smart Warranty แจ้งเตือนคุณเมื่อถึงกำหนดการเตือนได้ การเตือนจะอยู่บนอุปกรณ์นี้เท่านั้น';

  @override
  String get primerAllow => 'อนุญาต';

  @override
  String get primerLater => 'ไว้ทีหลัง';

  @override
  String get notifHiddenCustomBody => 'คุณมีการเตือน เปิดแอปเพื่อดู';

  @override
  String get remAdd => 'เพิ่มการเตือน';

  @override
  String get remDeletedSnack => 'ลบการเตือนแล้ว';

  @override
  String remRepeatsEvery(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days วัน',
      one: 'วัน',
    );
    return 'ทำซ้ำทุก $_temp0';
  }

  @override
  String get remFormNewTitle => 'การเตือนใหม่';

  @override
  String get remFormEditTitle => 'แก้ไขการเตือน';

  @override
  String get remFieldItem => 'รายการสิ่งของ';

  @override
  String get remFieldTitle => 'หัวข้อ';

  @override
  String get remFieldDate => 'วันที่';

  @override
  String get remFieldTime => 'เวลา';

  @override
  String get remFieldRepeat => 'ทำซ้ำ';

  @override
  String get remRepeatNone => 'ไม่ทำซ้ำ';

  @override
  String get remRepeatEveryN => 'ตามจำนวนวัน';

  @override
  String get remRepeatDaysField => 'จำนวนวันระหว่างการเตือน';

  @override
  String get remErrItem => 'เลือกรายการสิ่งของ';

  @override
  String get remNoItemsTitle => 'เพิ่มรายการก่อน';

  @override
  String get remNoItemsBody =>
      'การเตือนต้องผูกกับรายการ เพิ่มรายการก่อน แล้วจึงตั้งการเตือน';

  @override
  String get remErrTitle => 'กรุณากรอกหัวข้อ';

  @override
  String get remErrTitleLong => 'ใช้ได้ไม่เกิน 80 ตัวอักษร';

  @override
  String get remErrDate => 'เลือกวันที่';

  @override
  String get remErrPast => 'เลือกวันนี้หรือวันที่หลังจากนี้';

  @override
  String get remErrRepeat => 'ใช้ตัวเลขตั้งแต่ 1 ถึง 365';

  @override
  String get scanReviewTitle => 'ตรวจสอบรายละเอียด';

  @override
  String get scanDiscardTitle => 'ละทิ้งข้อมูลที่สแกนหรือไม่';

  @override
  String get scanReading => 'กำลังอ่านใบเสร็จ…';

  @override
  String scanFoundCount(int count) {
    return 'พบ $count รายละเอียด';
  }

  @override
  String get scanFromReceipt => 'จากใบเสร็จ';

  @override
  String get scanTapToEnter => '—  (แตะเพื่อกรอก)';

  @override
  String scanReceiptSays(String value) {
    return 'ใบเสร็จระบุว่า: $value';
  }

  @override
  String get scanUseValue => 'ใช้';

  @override
  String scanWarrantyLastTime(String duration, String name) {
    return 'ครั้งที่แล้วคุณกรอก $duration สำหรับ $name';
  }

  @override
  String get scanNothingRead =>
      'ไม่สามารถอ่านข้อความบนใบเสร็จได้ คุณยังกรอกเองได้ รูปภาพถูกแนบไว้แล้ว';

  @override
  String get scanRetake => 'ถ่ายใหม่';

  @override
  String get scanMoreDetails => 'รายละเอียดเพิ่มเติม';

  @override
  String get scanZoomReceipt => 'ขยายรูปภาพใบเสร็จ';

  @override
  String get quickAddScanCode => 'สแกนรหัส';

  @override
  String get codeScanTitle => 'สแกนรหัส';

  @override
  String get codeScanHint => 'ชี้กล้องไปที่บาร์โค้ดหรือ QR code';

  @override
  String get codeManual => 'กรอกรหัสเอง';

  @override
  String get codeManualLabel => 'รหัส';

  @override
  String get codeFlashTooltip => 'แฟลช';

  @override
  String get codeCameraError => 'เปิดกล้องไม่ได้ คุณยังป้อนรหัสด้วยตนเองได้';

  @override
  String codeMatchTitle(String name) {
    return 'คุณบันทึก $name ไว้แล้ว';
  }

  @override
  String get codeUseAsSerial => 'ใช้เป็นหมายเลขซีเรียลหรือไม่';

  @override
  String codeUseAsSerialBody(String serial) {
    return 'รหัสนี้ดูเหมือนหมายเลขซีเรียล: $serial';
  }

  @override
  String get codeNotSerial => 'ไม่';

  @override
  String get codePrimerBody =>
      'อนุญาตให้เข้าถึงกล้องเพื่อสแกนรหัสหรือไม่ ไม่มีข้อมูลใดออกจากอุปกรณ์ของคุณ';

  @override
  String get codeDeniedBody =>
      'ยังไม่ได้รับอนุญาตให้ใช้กล้อง จึงสแกนรหัสไม่ได้';

  @override
  String get codeBlockedBody =>
      'การเข้าถึงกล้องถูกปิดอยู่ เปิดได้ในการตั้งค่าระบบเพื่อสแกนรหัส';

  @override
  String get paywallTitle => 'Smart Warranty Premium';

  @override
  String get paywallSubtitle => 'ปกป้องข้าวของในบ้านของคุณอย่างครบถ้วน';

  @override
  String get benefitItems => 'เพิ่มรายการสิ่งของได้ไม่จำกัด';

  @override
  String get benefitPdf => 'รายงาน PDF สำหรับประกันภัย';

  @override
  String get benefitBackup => 'สำรองข้อมูลพร้อมรูปภาพและใบเสร็จ';

  @override
  String get benefitAppLock => 'ล็อกแอป';

  @override
  String get benefitOcr => 'สแกนใบเสร็จได้ไม่จำกัด';

  @override
  String get benefitAttachments => 'แนบไฟล์ได้ไม่จำกัดต่อรายการ';

  @override
  String get benefitCsv => 'ส่งออก CSV';

  @override
  String get planYearly => 'แพ็กเกจรายปี';

  @override
  String get planMonthly => 'แพ็กเกจรายเดือน';

  @override
  String get planLifetime => 'ตลอดชีพ';

  @override
  String pricePerYear(String price) {
    return '$price/ปี';
  }

  @override
  String pricePerMonth(String price) {
    return '$price/เดือน';
  }

  @override
  String paywallSave(int percent) {
    return 'ประหยัด $percent%';
  }

  @override
  String paywallTrialDays(int days) {
    return 'ทดลองใช้ฟรี $days วัน';
  }

  @override
  String get paywallTrialGeneric => 'ทดลองใช้ฟรี';

  @override
  String paywallCtaTrialDays(int days) {
    return 'ทดลองใช้ฟรี $days วัน';
  }

  @override
  String get paywallCtaTrial => 'ทดลองใช้ฟรี';

  @override
  String get paywallCtaBuy => 'ซื้อ';

  @override
  String paywallTrialTermsDays(int days, String price) {
    return 'หลังทดลองใช้ $days วัน จะต่ออายุอัตโนมัติในราคา $price จนกว่าคุณจะยกเลิก ยกเลิกได้ทุกเมื่อบน Google Play';
  }

  @override
  String paywallTrialTerms(String price) {
    return 'หลังช่วงทดลองใช้ฟรี จะต่ออายุอัตโนมัติในราคา $price จนกว่าคุณจะยกเลิก ยกเลิกได้ทุกเมื่อบน Google Play';
  }

  @override
  String paywallRenewTerms(String price) {
    return '$price ต่ออายุอัตโนมัติจนกว่าคุณจะยกเลิก ยกเลิกได้ทุกเมื่อบน Google Play';
  }

  @override
  String get paywallLifetimeTerms => 'ชำระครั้งเดียว ไม่มีการต่ออายุอัตโนมัติ';

  @override
  String get paywallClose => 'ปิด';

  @override
  String get paywallRestore => 'กู้คืนการซื้อ';

  @override
  String get paywallTerms => 'ข้อกำหนด';

  @override
  String get paywallPrivacy => 'ความเป็นส่วนตัว';

  @override
  String get paywallOfferingError => 'ไม่สามารถโหลดแพ็กเกจได้';

  @override
  String get paywallBuying => 'กำลังดำเนินการซื้อ';

  @override
  String get paywallPending =>
      'การซื้อของคุณอยู่ระหว่างดำเนินการ Premium จะเปิดใช้งานเมื่อเสร็จสมบูรณ์';

  @override
  String get paywallFailed => 'การซื้อไม่สำเร็จ โปรดลองอีกครั้งภายหลัง';

  @override
  String get paywallWelcomeTitle => 'ยินดีต้อนรับสู่ Premium';

  @override
  String get paywallContinue => 'ต่อไป';

  @override
  String get restoreDone => 'กู้คืน Premium แล้ว';

  @override
  String get restoreNone => 'ไม่พบการซื้อที่จะกู้คืน';

  @override
  String get restoreFailed => 'กู้คืนไม่สำเร็จ ข้อมูลของคุณไม่ถูกเปลี่ยนแปลง';

  @override
  String get purchaseRestoreFailed =>
      'กู้คืนการซื้อไม่สำเร็จ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get restoreBackupAction => 'กู้คืนข้อมูลสำรอง';

  @override
  String get premiumLabel => 'Premium';

  @override
  String get paywallCardAction => 'ดู Premium';

  @override
  String itemsLimitTitle(int limit) {
    return 'คุณใช้รายการสิ่งของฟรีครบ $limit/$limit แล้ว';
  }

  @override
  String get itemsLimitBody =>
      'อัปเกรดเป็น Premium เพื่อเพิ่มรายการสิ่งของได้ไม่จำกัด รายการที่มีอยู่จะไม่เปลี่ยนแปลง';

  @override
  String get settingsSecuritySection => 'ความปลอดภัย';

  @override
  String get lockSettingTitle => 'ล็อกแอป';

  @override
  String get lockAutoLockTitle => 'ล็อกหลังจาก';

  @override
  String get lockTimeoutImmediate => 'ทันที';

  @override
  String get lockTimeout1m => '1 นาที';

  @override
  String get lockTimeout5m => '5 นาที';

  @override
  String get lockScreenTitle => 'Smart Warranty ถูกล็อกอยู่';

  @override
  String get lockScreenBody =>
      'ใช้ลายนิ้วมือ ใบหน้า หรือล็อกหน้าจอเพื่อเปิด เนื้อหาจะถูกซ่อนจากหน้าจอแอปล่าสุด';

  @override
  String get lockUnlock => 'ปลดล็อก';

  @override
  String get lockAuthReasonUnlock => 'ปลดล็อก Smart Warranty';

  @override
  String get lockAuthReasonEnable => 'ยืนยันเพื่อเปิดการล็อกแอป';

  @override
  String get lockAuthReasonDisable => 'ยืนยันเพื่อปิดการล็อกแอป';

  @override
  String get lockEnableTitle => 'เปิดการล็อกแอป';

  @override
  String get lockEnableBody =>
      'การแจ้งเตือนจะไม่แสดงชื่อสิ่งของขณะเปิดการล็อกแอป การล็อกแอปเพียงป้องกันไม่ให้ผู้อื่นเปิดแอป และไม่ได้เพิ่มการเข้ารหัส';

  @override
  String get lockEnableConfirm => 'เปิด';

  @override
  String get lockNoScreenLockTitle => 'ตั้งค่าล็อกหน้าจอก่อน';

  @override
  String get lockNoScreenLockBody =>
      'การล็อกแอปใช้การล็อกหน้าจอของโทรศัพท์ ตั้งค่าในการตั้งค่าระบบ แล้วลองอีกครั้ง';

  @override
  String get lockOpenSecuritySettings => 'เปิดการตั้งค่าความปลอดภัย';

  @override
  String get lockTurnedOffTitle => 'ปิดการล็อกแอปแล้ว';

  @override
  String get lockTurnedOffBody =>
      'โทรศัพท์ของคุณไม่มีการล็อกหน้าจอแล้ว จึงปิดการล็อกแอป ตั้งค่าการล็อกหน้าจอ แล้วเปิดการล็อกแอปอีกครั้งในการตั้งค่า';

  @override
  String get settingsUpgradeShort => 'อัปเกรด';

  @override
  String get settingsManageShort => 'จัดการ';

  @override
  String settingsFreeUsage(int used, int limit) {
    return 'ใช้ไปแล้ว $used/$limit รายการฟรี';
  }

  @override
  String get backupLastToday => 'วันนี้';

  @override
  String backupLastDaysAgo(int count) {
    return '$count วันที่แล้ว';
  }

  @override
  String get backupLastNever => 'ยังไม่เคย';

  @override
  String get settingsPremiumActive => 'Premium เปิดใช้งานอยู่';

  @override
  String get settingsPremiumLifetime => 'ตลอดชีพ';

  @override
  String settingsPremiumUntil(String date) {
    return 'ใช้ได้ถึง $date';
  }

  @override
  String get settingsAppearanceSection => 'รูปลักษณ์';

  @override
  String get settingsThemeTitle => 'ธีม';

  @override
  String get themeSystem => 'ตามระบบ';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get themeDark => 'มืด';

  @override
  String get settingsComfortTitle => 'มุมมองสบายตา';

  @override
  String get settingsComfortHint =>
      'ข้อความและปุ่มใหญ่ขึ้น มีป้ายกำกับใต้ไอคอน และการ์ดที่เรียบง่ายขึ้น';

  @override
  String get settingsDynamicColorTitle => 'สีไดนามิก';

  @override
  String get settingsDynamicColorHint =>
      'ใช้สีเน้นของระบบ ต้องใช้ Android 12 ขึ้นไป สีสถานะการรับประกันยังคงเดิม';

  @override
  String get comfortPreviewItemName => 'เครื่องซักผ้า';

  @override
  String get comfortPreviewBrand => 'Samsung';

  @override
  String get comfortPreviewRoom => 'ห้องซักรีด';

  @override
  String get onboardingSkip => 'ข้าม';

  @override
  String get onboardingContinue => 'ต่อไป';

  @override
  String get onboardingStart => 'เริ่มต้นใช้งาน';

  @override
  String get onboardingStep1Title => 'ใบเสร็จทั้งหมดอยู่ในที่เดียว';

  @override
  String get onboardingStep1Body =>
      'ถ่ายใบเสร็จและบัตรรับประกัน แล้วค้นหาเจอใน 2 วินาที';

  @override
  String get onboardingStep2Title => 'ไม่พลาดกำหนดการรับประกัน';

  @override
  String get onboardingStep2Body =>
      'เตือนล่วงหน้า 30 วัน 7 วัน และในวันหมดอายุ';

  @override
  String get onboardingStep3Title => 'เป็นส่วนตัวบนโทรศัพท์ของคุณ';

  @override
  String get onboardingStep3Body =>
      'ไม่ต้องมีบัญชี ใบเสร็จ หมายเลขซีเรียล และบันทึกถูกเข้ารหัสและอยู่บนโทรศัพท์เครื่องนี้เท่านั้น';

  @override
  String onboardingPageOf(int current, int total) {
    return 'ขั้นตอนที่ $current จาก $total';
  }

  @override
  String get quickSetupTitle => 'ตั้งค่าอย่างรวดเร็ว';

  @override
  String get quickSetupSubtitle => 'เลือกสกุลเงินและรูปแบบการแสดงผล';

  @override
  String get quickSetupCurrencyHint =>
      'ใช้กับรายการใหม่และยอดรวม เลือกให้ตามภาษาของคุณ';

  @override
  String get onboardingStep1Note =>
      'ไม่ต้องมีบัญชี · ข้อมูลอยู่บนโทรศัพท์ของคุณ';

  @override
  String get onboardingStep2Note =>
      'เปลี่ยนช่วงเวลาแจ้งเตือนได้ทุกเมื่อในการตั้งค่า';

  @override
  String get onboardingStep3Note => 'ล็อกแอปด้วยลายนิ้วมือหรือใบหน้า';

  @override
  String get quickSetupBadge => 'ขั้นตอนสุดท้าย';

  @override
  String get quickSetupNote => 'คุณเปลี่ยนได้ภายหลังในการตั้งค่า';

  @override
  String get quickSetupPreview => 'ตัวอย่าง';

  @override
  String get settingsCurrencyTitle => 'สกุลเงิน';

  @override
  String get currencyPickerTitle => 'เลือกสกุลเงิน';

  @override
  String get currencySearchHint => 'ค้นหาด้วยรหัสสกุลเงิน';

  @override
  String get settingsBackupSection => 'สำรองและย้ายข้อมูล';

  @override
  String get settingsOrganizeSection => 'จัดระเบียบ';

  @override
  String get settingsBackupSub => 'บันทึกรายการของคุณลงในไฟล์';

  @override
  String get settingsRestoreSub => 'นำรายการกลับมาจากข้อมูลสำรอง';

  @override
  String get settingsImportSub => 'เพิ่มรายการจากสเปรดชีต';

  @override
  String get settingsExportSub => 'บันทึกรายการของคุณเป็นสเปรดชีต';

  @override
  String get backupTitle => 'สำรองข้อมูล';

  @override
  String get restoreTitle => 'กู้คืน';

  @override
  String get backupStepContent => 'เนื้อหา';

  @override
  String get backupStepPassword => 'รหัสผ่าน';

  @override
  String get backupStepSave => 'บันทึก';

  @override
  String backupFreeWarning(int files) {
    return 'ข้อมูลสำรองนี้จะไม่รวมรูปภาพและใบเสร็จ $files รายการ ใบเสร็จคือหลักฐานของคุณเมื่อเคลมประกัน Premium สำรองข้อมูลได้ครบทั้งหมด';
  }

  @override
  String get backupThumbsOnly => 'เก็บเฉพาะภาพย่อ';

  @override
  String get backupTooLarge =>
      'ข้อมูลสำรองนี้ใหญ่กว่า 2 GB เก็บเฉพาะภาพย่อเพื่อให้เล็กลง';

  @override
  String get backupTooLargeThumbs =>
      'ข้อมูลสำรองนี้ยังใหญ่กว่า 2 GB เพราะใบเสร็จและเอกสารยังเก็บเป็นต้นฉบับ';

  @override
  String get backupContinue => 'ต่อไป';

  @override
  String get backupPasswordLabel => 'รหัสผ่าน';

  @override
  String get backupPasswordConfirm => 'ยืนยันรหัสผ่าน';

  @override
  String get backupPasswordShow => 'แสดงรหัสผ่าน';

  @override
  String get backupPasswordHide => 'ซ่อนรหัสผ่าน';

  @override
  String get backupPasswordHelp => 'อย่างน้อย 8 ตัวอักษร';

  @override
  String get backupPasswordTooShort => 'ใช้อย่างน้อย 8 ตัวอักษร';

  @override
  String get backupPasswordMismatch => 'รหัสผ่านไม่ตรงกัน';

  @override
  String get backupStrengthWeak => 'อ่อน';

  @override
  String get backupStrengthFair => 'ปานกลาง';

  @override
  String get backupStrengthStrong => 'แข็งแรง';

  @override
  String get backupPasswordWarning =>
      'Smart Warranty ไม่สามารถกู้คืนรหัสผ่านนี้ได้ โปรดเก็บไว้ในที่ปลอดภัย';

  @override
  String get backupPasswordSaved => 'ฉันเก็บรหัสผ่านไว้ในที่ปลอดภัยแล้ว';

  @override
  String get backupNotEstimated => 'ยังไม่ได้ประมาณ';

  @override
  String get backupMissingLength => 'ป้อนรหัสผ่านอย่างน้อย 8 ตัวอักษร';

  @override
  String get backupMissingConfirm => 'ป้อนรหัสผ่านเดิมอีกครั้ง';

  @override
  String get backupMissingTick => 'ทำเครื่องหมายในช่องเมื่อเก็บรหัสผ่านแล้ว';

  @override
  String get backupSaving => 'กำลังสำรองข้อมูล…';

  @override
  String backupProgress(int done, int total) {
    return '$done จาก $total';
  }

  @override
  String get backupPicking => 'เลือกที่บันทึกไฟล์';

  @override
  String get backupNotSavedTitle => 'ยังไม่ได้บันทึก';

  @override
  String get backupNotSavedBody =>
      'ข้อมูลสำรองพร้อมแล้ว แต่คุณยังไม่ได้เลือกที่บันทึก';

  @override
  String get backupChooseLocation => 'เลือกตำแหน่ง';

  @override
  String get backupLeave => 'ออก';

  @override
  String backupDoneTitle(int items) {
    return 'สำรองข้อมูล $items รายการแล้ว';
  }

  @override
  String get backupDoneTip =>
      'เก็บไฟล์ไว้ที่อื่นนอกจากโทรศัพท์เครื่องนี้ เช่น Google Drive หรือคอมพิวเตอร์ ถ้าโทรศัพท์หาย คุณก็ยังกู้คืนได้';

  @override
  String backupDoneSkippedFields(int count) {
    return 'อ่านช่องข้อมูลไม่ได้ $count ช่อง จึงเว้นว่างไว้';
  }

  @override
  String backupDoneSkippedFiles(int count) {
    return 'อ่านไฟล์ไม่ได้ $count ไฟล์ จึงไม่ได้อยู่ในข้อมูลสำรอง';
  }

  @override
  String get backupDone => 'เสร็จสิ้น';

  @override
  String get backupFailedStorage => 'พื้นที่ว่างไม่พอสำหรับการสำรองข้อมูล';

  @override
  String get backupFailedGeneric => 'ไม่สามารถสำรองข้อมูลได้';

  @override
  String get backupTryAgain => 'ลองอีกครั้ง';

  @override
  String get backupStopTitle => 'หยุดการสำรองข้อมูลหรือไม่';

  @override
  String get backupStopBody => 'ไฟล์ที่ยังไม่เสร็จจะถูกลบ';

  @override
  String get backupStopConfirm => 'หยุด';

  @override
  String get backupKeepGoing => 'ทำต่อ';

  @override
  String get backupContentHeading => 'จะสำรองข้อมูลอะไรบ้าง';

  @override
  String get backupStatItems => 'รายการ';

  @override
  String get backupStatFiles => 'รูปภาพและเอกสาร';

  @override
  String backupLastAt(String when) {
    return 'สำรองข้อมูลล่าสุด: $when';
  }

  @override
  String backupThumbsOnlyBody(String size) {
    return 'ไฟล์เล็กลง ประมาณ $size ใบเสร็จยังคงเป็นต้นฉบับ';
  }

  @override
  String get backupEncryptedNote =>
      'ไฟล์สำรองข้อมูลจะเข้ารหัสด้วยรหัสผ่านที่คุณตั้งในขั้นตอนถัดไป';

  @override
  String get backupPasswordHeading => 'ตั้งรหัสผ่านสำหรับข้อมูลสำรอง';

  @override
  String get backupBack => 'ย้อนกลับ';

  @override
  String get backupDoneBody =>
      'รูปภาพและใบเสร็จอยู่ในไฟล์ และเข้ารหัสด้วยรหัสผ่านของคุณ';

  @override
  String get backupDoneBodyNoFiles =>
      'ไฟล์นี้ไม่มีรูปภาพและใบเสร็จ และเข้ารหัสด้วยรหัสผ่านของคุณ';

  @override
  String backupFileSummary(int items, int files, String size) {
    return '$items รายการ · $files ไฟล์ · $size';
  }

  @override
  String backupFileSummaryNoFiles(int items, String size) {
    return '$items รายการ · $size';
  }

  @override
  String get restoreChoosePrompt =>
      'เลือกไฟล์สำรองข้อมูล (.swbackup) ที่ต้องการกู้คืน';

  @override
  String get restoreChooseFile => 'เลือกไฟล์';

  @override
  String restorePasswordPrompt(String name) {
    return 'กรอกรหัสผ่านของ $name';
  }

  @override
  String get restoreOpen => 'เปิด';

  @override
  String get restoreWrongPassword => 'รหัสผ่านไม่ถูกต้อง';

  @override
  String get restoreErrCorrupted =>
      'ไฟล์สำรองข้อมูลเสียหายหรือไม่สมบูรณ์ ไม่มีสิ่งใดบนโทรศัพท์เครื่องนี้ถูกเปลี่ยนแปลง';

  @override
  String get restoreErrNotBackup =>
      'นี่ไม่ใช่ไฟล์สำรองข้อมูลของ Smart Warranty';

  @override
  String get restoreErrNewer =>
      'ข้อมูลสำรองนี้สร้างโดยแอปเวอร์ชันที่ใหม่กว่า อัปเดตแอปแล้วลองอีกครั้ง';

  @override
  String get restoreNoFiles => 'ข้อมูลสำรองนี้ไม่มีรูปภาพหรือใบเสร็จ';

  @override
  String get restoreThumbsOnly => 'รูปบางรูปในข้อมูลสำรองนี้เป็นเพียงภาพย่อ';

  @override
  String get restoreUpdateExisting =>
      'อัปเดตรายการที่มีอยู่แล้วหากข้อมูลสำรองใหม่กว่า';

  @override
  String get restoreAction => 'กู้คืน';

  @override
  String get restoring => 'กำลังกู้คืน…';

  @override
  String get restoreKeepOpenNote => 'โปรดเปิดแอปไว้จนกว่าการกู้คืนจะเสร็จ';

  @override
  String restoreDoneTitle(int added) {
    return 'กู้คืน $added รายการแล้ว';
  }

  @override
  String restoreDoneSkipped(int count) {
    return 'ข้าม $count รายการที่มีอยู่แล้ว';
  }

  @override
  String restoreDoneReplaced(int count) {
    return 'อัปเดต $count รายการแล้ว';
  }

  @override
  String restoreDoneFiles(int count) {
    return 'กู้คืนไฟล์ไม่สำเร็จ $count ไฟล์';
  }

  @override
  String restoreDamaged(int count) {
    return 'กู้คืนระเบียนที่เสียหายไม่ได้ $count รายการ';
  }

  @override
  String get restoreFailedStorage =>
      'พื้นที่ว่างไม่พอสำหรับการกู้คืน เพิ่มพื้นที่ว่างในโทรศัพท์เครื่องนี้ แล้วลองอีกครั้ง ข้อมูลของคุณไม่ถูกเปลี่ยนแปลง';

  @override
  String get restoreRetryNote =>
      'การกู้คืนครั้งล่าสุดไม่เสร็จสมบูรณ์ ข้อมูลของคุณไม่ถูกเปลี่ยนแปลง ป้อนรหัสผ่านเพื่อลองอีกครั้ง';

  @override
  String get restoreChooseOther => 'เลือกไฟล์อื่น';

  @override
  String get backupBannerTitle => 'สำรองข้อมูลรายการสิ่งของของคุณ';

  @override
  String get backupBannerBody =>
      'ผ่านมากว่า 30 วันแล้ว บันทึกข้อมูลสำรองไว้ เพื่อไม่ให้ใบเสร็จหายไปพร้อมโทรศัพท์ที่สูญหาย';

  @override
  String get backupBannerAction => 'สำรองข้อมูล';

  @override
  String get backupBannerDismiss => 'ปิด';

  @override
  String get csvImportTitle => 'นำเข้า CSV';

  @override
  String get csvExportTitle => 'ส่งออก CSV';

  @override
  String get csvPickPrompt =>
      'เลือกไฟล์ CSV ระบบจะจับคู่คอลัมน์ให้ และคุณปรับแก้ได้ในขั้นตอนถัดไป';

  @override
  String get csvPickAction => 'เลือกไฟล์';

  @override
  String get csvErrTooLarge => 'ไฟล์ใหญ่กว่า 5 MB';

  @override
  String get csvErrUnreadable => 'ไม่สามารถอ่านไฟล์ได้';

  @override
  String get csvErrEmpty => 'ไฟล์ไม่มีแถวข้อมูล';

  @override
  String csvFileSummary(int rows, int columns) {
    return '$rows แถว · $columns คอลัมน์';
  }

  @override
  String get csvAutoDetected => 'ตรวจพบอัตโนมัติ';

  @override
  String get csvMapTitle => 'จับคู่คอลัมน์กับช่องของ Smart Warranty';

  @override
  String get csvMapSkip => 'ข้าม';

  @override
  String get csvMapUnrecognized => 'ไม่รู้จัก';

  @override
  String get csvMapFileColumn => 'คอลัมน์ในไฟล์';

  @override
  String get csvMapNameRequired =>
      'จับคู่คอลัมน์กับ \"ชื่อ\" เพื่อดำเนินการต่อ';

  @override
  String get csvPreviewTitle => 'ตัวอย่างแถวแรก';

  @override
  String csvPreviewRow(int row) {
    return 'แถวที่ $row';
  }

  @override
  String csvImportRows(int count) {
    return 'นำเข้า $count แถว';
  }

  @override
  String get csvImportFailed => 'นำเข้าไม่สำเร็จ ไม่มีการเพิ่มข้อมูล';

  @override
  String csvOverLimitTitle(int count) {
    return 'อีก $count รายการต้องใช้ Premium';
  }

  @override
  String get csvOverLimitBody =>
      'แพ็กเกจฟรีเก็บได้ 25 รายการ อัปเกรดเพื่อเพิ่มส่วนที่เหลือ';

  @override
  String get csvViewErrors => 'ดูแถวที่ผิดพลาด';

  @override
  String get csvErrorsTitle => 'แถวที่ผิดพลาด';

  @override
  String csvErrorRow(int row, String reasons) {
    return 'แถวที่ $row: $reasons';
  }

  @override
  String get csvShareErrors => 'แชร์';

  @override
  String get csvDone => 'เสร็จสิ้น';

  @override
  String get csvRowDateInvalid => 'วันที่ไม่ถูกต้อง';

  @override
  String get csvRowPriceUnreadable => 'ไม่สามารถอ่านราคาได้';

  @override
  String get csvRowMonthsUnreadable =>
      'ไม่สามารถอ่านจำนวนเดือนของการรับประกันได้';

  @override
  String get csvRowCategoryTooLong => 'ชื่อหมวดหมู่ยาวเกินไป';

  @override
  String get csvRowRoomTooLong => 'ชื่อห้องยาวเกินไป';

  @override
  String get csvFieldId => 'ID';

  @override
  String get csvFieldName => 'ชื่อ';

  @override
  String get csvFieldCategory => 'หมวดหมู่';

  @override
  String get csvFieldRoom => 'ห้อง';

  @override
  String get csvFieldBrand => 'ยี่ห้อ';

  @override
  String get csvFieldModel => 'รุ่น';

  @override
  String get csvFieldSerial => 'หมายเลขซีเรียล';

  @override
  String get csvFieldBarcode => 'บาร์โค้ด';

  @override
  String get csvFieldPurchaseDate => 'วันที่ซื้อ';

  @override
  String get csvFieldPrice => 'ราคา';

  @override
  String get csvFieldCurrency => 'สกุลเงิน';

  @override
  String get csvFieldRetailer => 'ร้านค้า';

  @override
  String get csvFieldInvoiceNo => 'เลขที่ใบเสร็จ';

  @override
  String get csvFieldWarrantyMonths => 'จำนวนเดือนรับประกัน';

  @override
  String get csvFieldWarrantyEnd => 'วันสิ้นสุดการรับประกัน';

  @override
  String get csvFieldStatus => 'สถานะ';

  @override
  String get csvFieldNotes => 'บันทึก';

  @override
  String get csvExportDelimiter => 'ตัวคั่น';

  @override
  String get csvDelimComma => 'จุลภาค ( , )';

  @override
  String get csvDelimSemicolon => 'อัฒภาค ( ; )';

  @override
  String get csvExportHint =>
      'ใช้อัฒภาคหากสเปรดชีตของคุณแสดงทุกอย่างในคอลัมน์เดียว';

  @override
  String get csvExportAction => 'ส่งออก';

  @override
  String get csvExportFailed => 'ไม่สามารถส่งออกไฟล์ได้';

  @override
  String get settingsVersionTitle => 'เวอร์ชัน';

  @override
  String get diagnosticsTitle => 'การวินิจฉัย';

  @override
  String get diagnosticsScheduled => 'การเตือนที่ตั้งเวลาไว้';

  @override
  String get diagnosticsSchedulerError => 'ข้อผิดพลาดล่าสุดของตัวตั้งเวลา';

  @override
  String get diagnosticsAppError => 'ข้อผิดพลาดล่าสุดของแอป';

  @override
  String get diagnosticsNone => 'ไม่มี';

  @override
  String get diagnosticsDataSize => 'ขนาดข้อมูล';

  @override
  String get galleryTitle => 'แกลเลอรีการออกแบบ';

  @override
  String get galleryItemFridge => 'ตู้เย็น';

  @override
  String get galleryItemWasher => 'เครื่องซักผ้า';

  @override
  String get galleryItemMicrowave => 'ไมโครเวฟ';

  @override
  String get galleryItemFan => 'พัดลมตั้งพื้น';

  @override
  String get galleryRoom => 'ห้องครัว';

  @override
  String get galleryPaywallTitle => 'จำกัด 25 รายการ';

  @override
  String get galleryPaywallBody => 'อัปเกรดเพื่อเพิ่มได้ไม่จำกัด';

  @override
  String get galleryButtonSave => 'บันทึก';

  @override
  String get galleryButtonTonal => 'โทนสี';

  @override
  String get galleryButtonCancel => 'ยกเลิก';

  @override
  String get galleryButtonText => 'ข้อความ';

  @override
  String get galleryEmptyTitle => 'ยังไม่มีรายการสิ่งของ';

  @override
  String get galleryEmptyBody =>
      'เพิ่มรายการสิ่งของชิ้นแรกเพื่อติดตามการรับประกัน';

  @override
  String get galleryEmptyAction => 'เพิ่มรายการสิ่งของ';

  @override
  String get settingsSupportSection => 'ความช่วยเหลือ';

  @override
  String get feedbackTitle => 'ส่งความคิดเห็น';

  @override
  String get feedbackSubtitle => 'ส่งอีเมลถึงเราพร้อมรายละเอียดอุปกรณ์ของคุณ';

  @override
  String get feedbackPreviewTitle => 'ตัวอย่างอีเมลของคุณ';

  @override
  String get feedbackPreviewNote =>
      'อีเมลของคุณจะมีเฉพาะข้อมูลนี้เท่านั้น จะไม่มีรายการสิ่งของของคุณแนบไปด้วย';

  @override
  String feedbackDevice(String value) {
    return 'อุปกรณ์: $value';
  }

  @override
  String feedbackAndroid(String value) {
    return 'Android: $value';
  }

  @override
  String feedbackAppVersion(String value) {
    return 'เวอร์ชันแอป: $value';
  }

  @override
  String feedbackLocale(String value) {
    return 'ภาษา: $value';
  }

  @override
  String get feedbackSend => 'ส่ง';

  @override
  String get feedbackSubject => 'ความคิดเห็นเกี่ยวกับ Smart Warranty';

  @override
  String feedbackNoMail(String email) {
    return 'ไม่พบแอปอีเมล คัดลอกที่อยู่แล้ว: $email';
  }

  @override
  String get rateTitle => 'ให้คะแนนแอป';

  @override
  String get shareTitle => 'บอกเพื่อน';

  @override
  String shareText(String url) {
    return 'ฉันเก็บการรับประกันไว้ใน Smart Warranty เป็นส่วนตัวและใช้งานแบบออฟไลน์ได้: $url';
  }

  @override
  String get settingsLegalSection => 'ข้อมูลทางกฎหมาย';

  @override
  String get privacyPolicyTitle => 'นโยบายความเป็นส่วนตัว';

  @override
  String get termsTitle => 'ข้อกำหนดการให้บริการ';

  @override
  String get licensesTitle => 'สัญญาอนุญาตโอเพนซอร์ส';

  @override
  String get settingsDangerSection => 'โซนอันตราย';

  @override
  String get wipeTitle => 'ลบข้อมูลทั้งหมด';

  @override
  String get wipeSubtitle =>
      'ลบรายการสิ่งของ ไฟล์ และการตั้งค่าทั้งหมดบนอุปกรณ์นี้';

  @override
  String get wipeDialogTitle => 'ลบข้อมูลทั้งหมดหรือไม่';

  @override
  String get wipeDialogBody =>
      'รายการสิ่งของ รูปภาพ เอกสาร การเตือน และการตั้งค่าทั้งหมดบนอุปกรณ์นี้จะถูกลบและกู้คืนไม่ได้ ไฟล์สำรองข้อมูล (.swbackup) และไฟล์ CSV ที่คุณส่งออกไว้แล้วจะยังอยู่ในที่ที่คุณบันทึกไว้ แพ็กเกจ Premium ของคุณผูกกับบัญชี Google Play และจะไม่ได้รับผลกระทบ';

  @override
  String get wipeConfirmWord => 'ลบ';

  @override
  String wipeTypePrompt(String word) {
    return 'พิมพ์ $word เพื่อยืนยัน';
  }

  @override
  String get wipeConfirmButton => 'ลบทั้งหมด';

  @override
  String get wipeRunning => 'กำลังลบ…';

  @override
  String get wipeFailed => 'ไม่สามารถลบทั้งหมดได้ โปรดลองอีกครั้ง';

  @override
  String get wipeRetry => 'ลองอีกครั้ง';

  @override
  String get actionRetry => 'ลองอีกครั้ง';

  @override
  String get actionGoBack => 'ย้อนกลับ';

  @override
  String get unreadableTitle => 'คีย์เข้ารหัสสูญหาย';

  @override
  String get unreadableBody =>
      'หมายเลขซีเรียล เลขที่ใบแจ้งหนี้ บันทึก และไฟล์แนบจะอ่านไม่ได้อีกต่อไป ส่วนที่เหลือยังเก็บไว้ได้';

  @override
  String get unreadableAction => 'รีเซ็ตคีย์';

  @override
  String get keyResetDialogTitle => 'รีเซ็ตคีย์เข้ารหัสหรือไม่';

  @override
  String get keyResetDialogLost =>
      'จะถูกลบ: หมายเลขซีเรียล เลขที่ใบแจ้งหนี้ บันทึก ไฟล์แนบ และฉบับร่าง';

  @override
  String get keyResetDialogKept =>
      'จะเก็บไว้: ชื่อ แบรนด์ รุ่น วันที่ซื้อ ราคา วันที่รับประกัน การเตือน หมวดหมู่ และห้อง';

  @override
  String get keyResetFailed => 'รีเซ็ตคีย์ไม่ได้ โปรดลองอีกครั้ง';

  @override
  String get keyResetBannerTitle => 'รีเซ็ตคีย์เข้ารหัสแล้ว';

  @override
  String get keyResetBannerBody =>
      'หากคุณมีข้อมูลสำรอง ให้กู้คืนเพื่อนำหมายเลขซีเรียล บันทึก และไฟล์แนบกลับมา';

  @override
  String restoreDoneRepaired(int count) {
    return '$count รายการสิ่งของได้หมายเลขซีเรียล บันทึก และไฟล์กลับคืน';
  }

  @override
  String get dbUnavailableTitle => 'เปิดข้อมูลของคุณไม่ได้';

  @override
  String get dbUnavailableBody =>
      'ข้อมูลของคุณยังอยู่ในโทรศัพท์เครื่องนี้ แต่แอปเปิดไม่ได้ รีสตาร์ทแอปเพื่อลองอีกครั้ง';

  @override
  String get dbUnavailableAction => 'รีสตาร์ทแอป';

  @override
  String get keystoreStuckBody =>
      'แอปยังอ่านคีย์เข้ารหัสไม่ได้ รีสตาร์ทโทรศัพท์แล้วลองอีกครั้ง หากยังไม่ได้ผล คุณสามารถรีเซ็ตคีย์ได้ โดยหมายเลขซีเรียล บันทึก และไฟล์แนบจะถูกลบ ส่วนข้อมูลอื่นทั้งหมดจะยังอยู่';

  @override
  String get dbMigrationFailedBody =>
      'การอัปเดตนี้เปิดข้อมูลของคุณไม่ได้ ข้อมูลของคุณยังปลอดภัยอยู่ในโทรศัพท์เครื่องนี้ โปรดอัปเดตแอปอีกครั้งเมื่อมีการแก้ไข';

  @override
  String dbCorruptBody(String date) {
    return 'ไฟล์ข้อมูลของคุณเสียหาย ยังมีสำเนาจากวันที่ $date ที่สร้างไว้ก่อนการอัปเดตครั้งล่าสุดอยู่ในโทรศัพท์เครื่องนี้';
  }

  @override
  String get dbSnapshotRestoreAction => 'กู้คืนสำเนาก่อนหน้า';

  @override
  String dbSnapshotRestoreTitle(String date) {
    return 'กู้คืนสำเนาจากวันที่ $date ไหม';
  }

  @override
  String dbSnapshotRestoreBody(String date) {
    return 'รายการและไฟล์ที่เพิ่มหลังวันที่ $date จะหายไป จากนั้นแอปจะเริ่มใหม่';
  }

  @override
  String get dbSnapshotRestoreConfirm => 'กู้คืนและเริ่มใหม่';

  @override
  String get dbCorruptNoCopyBody =>
      'ไฟล์ข้อมูลของคุณเสียหายและเปิดไม่ได้ ไฟล์ยังคงอยู่ในโทรศัพท์เครื่องนี้ หากคุณมีไฟล์สำรองข้อมูล คุณสามารถกู้คืนจากไฟล์นั้นได้';

  @override
  String get dbBackupRestoreAction => 'กู้คืนจากข้อมูลสำรอง';

  @override
  String get dbBackupRestoreTitle => 'กู้คืนจากข้อมูลสำรองไหม';

  @override
  String get dbBackupRestoreBody =>
      'ข้อมูลที่เสียหายจะถูกเก็บแยกไว้ ไม่ถูกลบ แอปจะเริ่มใหม่ด้วยข้อมูลว่างและเปิดหน้ากู้คืน ซึ่งจะนำกลับมาเฉพาะสิ่งที่อยู่ในข้อมูลสำรอง เตรียมไฟล์ .swbackup และรหัสผ่านไว้ให้พร้อม การตั้งค่าเช่น ภาษา รูปลักษณ์ และการล็อกแอป ต้องตั้งใหม่ หากออกจากหน้ากู้คืน คุณจะเริ่มต้นด้วยข้อมูลว่าง';

  @override
  String get dbBackupRestoreConfirm => 'ดำเนินการต่อและเริ่มใหม่';

  @override
  String get settingsLanguageTitle => 'ภาษา';

  @override
  String get settingsLanguageSystem => 'ค่าเริ่มต้นของระบบ';

  @override
  String get supportTitle => 'ฝ่ายสนับสนุนของแบรนด์';

  @override
  String get supportCall => 'โทรเรื่องประกัน';

  @override
  String supportCallNumber(String phone) {
    return 'โทร $phone';
  }

  @override
  String get supportWebsite => 'เว็บไซต์';

  @override
  String get supportEmailAction => 'ส่งอีเมล';

  @override
  String supportVerifiedOn(String date) {
    return 'ตรวจสอบเมื่อ $date';
  }

  @override
  String supportSource(String date) {
    return 'สมุดรายชื่อฝ่ายสนับสนุน Smart Warranty อัปเดตเมื่อ $date';
  }

  @override
  String get supportStale =>
      'ไม่สามารถรับเวอร์ชันใหม่ได้ กำลังแสดงข้อมูลที่บันทึกไว้';

  @override
  String get supportNeedsBrand => 'รายการนี้ยังไม่มียี่ห้อ';

  @override
  String supportNoBrand(String brand) {
    return 'ยังไม่มีข้อมูลฝ่ายสนับสนุนของ $brand';
  }

  @override
  String get supportNotPublished =>
      'ยังไม่มีสมุดรายชื่อฝ่ายสนับสนุนสำหรับประเทศนี้';

  @override
  String get supportOffline =>
      'โหลดสมุดรายชื่อฝ่ายสนับสนุนไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get supportCountry => 'ประเทศ';

  @override
  String get supportCountryNeeded =>
      'เลือกประเทศของคุณเพื่อดูฝ่ายสนับสนุนของแบรนด์';

  @override
  String supportCountryChange(String country) {
    return '$country · เปลี่ยน';
  }

  @override
  String get supportEditBrand => 'แก้ไขแบรนด์';

  @override
  String get supportCountrySearch => 'ค้นหาประเทศ';

  @override
  String get supportChooseCountry => 'เลือกประเทศ';

  @override
  String get restoreStepFile => 'ไฟล์';

  @override
  String get restoreStepReview => 'ตรวจสอบ';

  @override
  String get restorePreviewNew => 'รายการใหม่';

  @override
  String get restorePreviewExisting => 'มีอยู่แล้ว';

  @override
  String get restorePreviewMissing => 'ไฟล์ที่หายไปหรือเสียหาย';

  @override
  String get restorePreviewKept => 'คงไว้ตามเดิม';

  @override
  String get restorePreviewUpdated => 'อัปเดตหากข้อมูลสำรองใหม่กว่า';

  @override
  String get csvResultToAdd => 'จะเพิ่ม';

  @override
  String get csvDiscardTitle => 'ทิ้งข้อมูลที่ยังไม่ได้บันทึกหรือไม่';

  @override
  String get csvResultAdded => 'เพิ่มแล้ว';

  @override
  String get csvResultDuplicates => 'ซ้ำ';

  @override
  String get csvResultErrors => 'ข้อผิดพลาด';

  @override
  String get csvExporting => 'กำลังส่งออก…';

  @override
  String get paywallLoading => 'กำลังโหลดแพ็กเกจ…';

  @override
  String get lockTimeoutNeedsLock => 'เปิดล็อกแอปเพื่อตั้งเวลานี้';

  @override
  String get reportsEmptyTitle => 'ยังไม่มีข้อมูลรายงาน';

  @override
  String get reportsEmptyBody =>
      'เพิ่มรายการและราคาเพื่อดูมูลค่ารวมและวันหมดประกัน';

  @override
  String get csvPickHint =>
      'ต้องมีคอลัมน์ชื่อ คุณจะเห็นตัวอย่างก่อนบันทึกข้อมูลใด ๆ';

  @override
  String get wizardStepBasic => 'ข้อมูลพื้นฐาน';

  @override
  String get wizardNext => 'ถัดไป';

  @override
  String get wizardBasicHint => 'มีชื่อและการรับประกันก็บันทึกได้แล้ว';

  @override
  String get wizardAttachHint => 'รูปใบเสร็จช่วยให้เคลมประกันได้ง่ายขึ้น';

  @override
  String get wizardOptionalHint => 'ไม่บังคับ กรอกภายหลังได้';

  @override
  String get detailSectionEmpty => 'ยังไม่มีข้อมูล';

  @override
  String get detailSectionAdd => 'เพิ่ม';

  @override
  String get codeOpenExisting => 'เปิดรายการที่มีอยู่';

  @override
  String get codeKeepCode => 'ใช้รหัสนี้ต่อไป';

  @override
  String get noWarrantyTitle => 'ยังไม่มีระยะเวลารับประกัน';

  @override
  String get noWarrantyBody => 'แอปจะไม่เตือนคุณเกี่ยวกับรายการนี้';

  @override
  String get noWarrantySave => 'บันทึกต่อไป';

  @override
  String get fieldResponsible => 'ผู้รับผิดชอบ';

  @override
  String get noResponsible => 'ยังไม่ได้กำหนด';

  @override
  String get householdTitle => 'สมาชิกในบ้าน';

  @override
  String get householdLocalNote =>
      'บันทึกไว้ในโทรศัพท์เครื่องนี้เท่านั้น ไม่ได้ซิงค์';

  @override
  String get householdEmpty => 'ยังไม่มีสมาชิก';

  @override
  String get householdEmptyBody =>
      'เพิ่มสมาชิกในครัวเรือนเพื่อระบุว่าใครดูแลรายการแต่ละชิ้น';

  @override
  String get householdAdd => 'เพิ่มสมาชิก';

  @override
  String get newMemberTitle => 'สมาชิกใหม่';

  @override
  String get editMemberTitle => 'แก้ไขสมาชิก';

  @override
  String get memberRoleLabel => 'บทบาท (ไม่บังคับ)';

  @override
  String get errRoleTooLong => 'บทบาทต้องยาวไม่เกิน 40 อักขระ';

  @override
  String get csvRowMemberTooLong => 'ชื่อผู้รับผิดชอบยาวเกินไป';

  @override
  String memberDeleteBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'สิ่งของ $count รายการจะไม่มีผู้รับผิดชอบ',
      zero: 'ไม่มีสิ่งของที่ได้รับผลกระทบ',
    );
    return '$_temp0';
  }

  @override
  String get coverageAddExtended => 'เพิ่มการรับประกันเพิ่มเติม';

  @override
  String get coverageAddReturn => 'เพิ่มกำหนดคืนสินค้า';

  @override
  String get coverageKindExtended => 'การรับประกันเพิ่มเติม';

  @override
  String get coverageKindReturn => 'กำหนดคืนสินค้า';

  @override
  String get coverageNameLabel => 'ชื่อ (ไม่บังคับ)';

  @override
  String get coverageStartLabel => 'วันที่เริ่ม';

  @override
  String get coverageEndLabel => 'วันที่สิ้นสุด';

  @override
  String get coverageReturnEndLabel => 'คืนได้ถึงวันที่';

  @override
  String get coverageProviderLabel => 'ผู้ให้บริการ (ไม่บังคับ)';

  @override
  String get coverageCostLabel => 'ค่าใช้จ่าย (ไม่บังคับ)';

  @override
  String coverageDaysChip(int count) {
    return '$count วัน';
  }

  @override
  String coverageMonthsChip(int count) {
    return '$count เดือน';
  }

  @override
  String coverageUntil(String date) {
    return 'ถึง $date';
  }

  @override
  String get coverageStateActive => 'ยังมีผล';

  @override
  String get coverageStateEnded => 'สิ้นสุดแล้ว';

  @override
  String get coverageStateUpcoming => 'ยังไม่เริ่ม';

  @override
  String get errCoverageEndRequired => 'เลือกวันที่สิ้นสุด';

  @override
  String get errCoverageEndBeforeStart => 'วันที่สิ้นสุดอยู่ก่อนวันที่เริ่ม';

  @override
  String errTooManyCoverages(int max) {
    return 'สูงสุด $max รายการต่อของหนึ่งชิ้น';
  }

  @override
  String get errReturnWindowDuplicate => 'ของชิ้นนี้มีกำหนดคืนสินค้าแล้ว';

  @override
  String get detailSectionCoverage => 'ความคุ้มครองอื่น';

  @override
  String notifReturnTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'เหลืออีก $days วันในการคืนสินค้า',
      zero: 'วันสุดท้ายที่คืนสินค้าได้',
    );
    return '$_temp0';
  }

  @override
  String notifReturnBody(String item, String date) {
    return '$item คืนได้ถึงวันที่ $date';
  }

  @override
  String get notifHiddenReturnBody =>
      'มีกำหนดคืนสินค้าใกล้หมดเวลา เปิดแอปเพื่อดู';

  @override
  String coverageRange(String start, String end) {
    return '$start – $end';
  }

  @override
  String get sharedTitle => 'ไฟล์ที่แชร์';

  @override
  String sharedCount(int count) {
    return 'จำนวนไฟล์: $count';
  }

  @override
  String sharedLeftOut(int count) {
    return 'ไฟล์ที่ข้ามไป: $count';
  }

  @override
  String get sharedLimits =>
      'รับได้ครั้งละไม่เกิน 10 รูปภาพหรือ PDF ไฟล์ละไม่เกิน 25 MB';

  @override
  String get sharedCreate => 'สร้างรายการสิ่งของใหม่';

  @override
  String get sharedAttach => 'แนบกับรายการสิ่งของที่มีอยู่';

  @override
  String get sharedPickItem => 'เลือกรายการสิ่งของ';

  @override
  String get sharedAttachAction => 'แนบ';

  @override
  String get sharedWaiting =>
      'มีไฟล์ที่แชร์รออยู่ ไฟล์จะแสดงเมื่อคุณทำรายการที่นี่เสร็จ';

  @override
  String sharedAttached(String name, int count) {
    return 'ไฟล์ที่แนบกับ $name: $count';
  }

  @override
  String sharedAttachedSome(int saved, int total) {
    return 'ไฟล์ที่แนบแล้ว: $saved จาก $total';
  }

  @override
  String get sweepTitle => 'เพิ่มทีละห้อง';

  @override
  String get sweepHint => 'เดินรอบบ้านแล้วถ่ายรูปสิ่งของทีละชิ้น';

  @override
  String get sweepPickRoom => 'คุณอยู่ห้องไหน';

  @override
  String get sweepNext => 'ชิ้นถัดไป';

  @override
  String sweepAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'เพิ่มแล้ว $count รายการ',
    );
    return '$_temp0';
  }

  @override
  String sweepMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count รายการยังไม่มีการรับประกัน เพิ่มข้อมูลเพื่อรับการเตือนก่อนหมดอายุ',
    );
    return '$_temp0';
  }

  @override
  String get sweepHome => 'ไปที่หน้าแรก';

  @override
  String get sweepAnotherRoom => 'เพิ่มห้องอื่น';

  @override
  String get sameReceiptTitle => 'เพิ่มรายการจากใบเสร็จนี้';

  @override
  String sameReceiptPriceOf(String name) {
    return 'ราคาของ $name';
  }

  @override
  String get sameReceiptPriceHint =>
      'นี่อาจเป็นยอดรวมของใบเสร็จ โปรดแก้เป็นราคาของชิ้นนี้เท่านั้น';

  @override
  String get scanLabelAction => 'สแกนฉลากเครื่อง';

  @override
  String get readAgainAction => 'อ่านอีกครั้ง';

  @override
  String get readSheetTitle => 'รายละเอียดที่พบ';

  @override
  String get readCheckHint =>
      'เทียบรหัสแต่ละตัวกับต้นฉบับ: 0 กับ O และ 1 กับ I สับสนได้ง่าย';

  @override
  String readCurrentValue(String value) {
    return 'ที่บันทึกไว้: $value';
  }

  @override
  String get readReceiptTotal => 'ยอดรวมในใบเสร็จ';

  @override
  String get readApply => 'นำไปใช้';

  @override
  String get readNothing =>
      'อ่านรายละเอียดไม่ได้ ภาพที่คมชัดและถ่ายใกล้จะได้ผลดีที่สุด';

  @override
  String get readNothingNew => 'ไม่มีอะไรใหม่: รายละเอียดเหล่านี้บันทึกไว้แล้ว';

  @override
  String get missingLabel => 'ยังขาด';

  @override
  String get missingWarranty => 'ไม่มีการรับประกัน';

  @override
  String get missingReceipt => 'ไม่มีใบเสร็จ';

  @override
  String get missingPhoto => 'ไม่มีรูปภาพ';

  @override
  String get missingSerial => 'ไม่มีหมายเลขซีเรียล';

  @override
  String healthScore(int percent) {
    return 'ข้อมูลครบ $percent%';
  }

  @override
  String healthNoWarranty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการไม่มีการรับประกัน',
    );
    return '$_temp0';
  }

  @override
  String healthNoReceipt(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการไม่มีใบเสร็จ',
    );
    return '$_temp0';
  }

  @override
  String healthNoPhoto(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการไม่มีรูปภาพ',
    );
    return '$_temp0';
  }

  @override
  String get digestTitle => 'สรุปประจำเดือนของคุณ';

  @override
  String digestExpiring(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'การรับประกัน $count รายการจะหมดใน $days วันข้างหน้า',
    );
    return '$_temp0';
  }

  @override
  String digestIncomplete(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count รายการมีข้อมูลไม่ครบ',
    );
    return '$_temp0';
  }

  @override
  String get digestBackup => 'ไม่ได้สำรองข้อมูลเกิน 30 วัน';

  @override
  String get setDigest => 'สรุปประจำเดือน';

  @override
  String get setDigestHint => 'ทุกวันที่ 1 ข้ามเดือนที่ไม่มีเรื่องต้องแจ้ง';

  @override
  String get checkupTitle => 'ตรวจสอบก่อนหมดประกัน';

  @override
  String get checkupOk => 'ปกติ';

  @override
  String get checkupProblem => 'มีปัญหา';

  @override
  String get checkupAllGood => 'ปกติทั้งหมด';

  @override
  String get checkupHint => 'ตอบให้ครบทุกข้อเพื่อเสร็จสิ้น';

  @override
  String get checkupClaim => 'เคลมประกัน';

  @override
  String get checkupContactSeller =>
      'ติดต่อร้านที่คุณซื้อและนำเอกสารการซื้อที่ยังมีอยู่ไปด้วย';

  @override
  String get checkupDisclaimer =>
      'นี่เป็นคำแนะนำสำหรับตรวจสอบด้วยตนเอง ไม่ได้ใช้แทนช่างหรือเงื่อนไขการรับประกันของผู้ผลิต อย่าแกะเครื่อง';

  @override
  String get checkupAllGoodSnack => 'ทุกอย่างดูปกติดี';

  @override
  String get notifActionCheck => 'ตรวจสอบ';

  @override
  String get checkScreen => 'หน้าจอไม่มีจุดเสีย เส้น หรือรอยด่าง';

  @override
  String get checkTvSpeakers => 'ลำโพงเสียงชัด ไม่แตกพร่า';

  @override
  String get checkTvPorts => 'พอร์ต HDMI และ USB ตรวจพบอุปกรณ์';

  @override
  String get checkTvWifi => 'Wi-Fi เชื่อมต่อได้ต่อเนื่อง';

  @override
  String get checkTvRemote => 'รีโมตและปุ่มใช้งานได้';

  @override
  String get checkTouch => 'หน้าจอสัมผัสตอบสนองทุกมุม';

  @override
  String get checkBattery => 'แบตเตอรี่ไม่หมดเร็วหรือบวม';

  @override
  String get checkCharging => 'ชาร์จไฟได้ต่อเนื่อง';

  @override
  String get checkSoundAndCamera => 'ลำโพง ไมโครโฟน และกล้องใช้งานได้';

  @override
  String get checkKeyboard => 'แป้นพิมพ์และทัชแพดใช้งานได้';

  @override
  String get checkLaptopPorts => 'การชาร์จและพอร์ตทั้งหมดใช้งานได้';

  @override
  String get checkLaptopHeat => 'พัดลมไม่ดังและเครื่องไม่ร้อนเกินไป';

  @override
  String get checkCooling => 'เย็นเร็วและทั่วถึง';

  @override
  String get checkDripping => 'เครื่องภายในห้องไม่มีน้ำหยด';

  @override
  String get checkNoise => 'ไม่มีเสียงหรือการสั่นผิดปกติ';

  @override
  String get checkSmell => 'ไม่มีกลิ่นผิดปกติ';

  @override
  String get checkAcRemote => 'รีโมตและทุกโหมดใช้งานได้';

  @override
  String get checkWashCycle => 'ซัก ล้าง และปั่นหมาดได้จนจบ';

  @override
  String get checkWaterLeak => 'ไม่มีน้ำรั่ว';

  @override
  String get checkDoorSeal => 'ประตูและขอบยางปิดสนิท';

  @override
  String get checkControls => 'ปุ่มและแผงควบคุมใช้งานได้';

  @override
  String get checkFridgeCold => 'ช่องแช่เย็นและช่องแช่แข็งเย็นพอ';

  @override
  String get checkFrost => 'ไม่มีน้ำขังหรือน้ำแข็งเกาะผิดปกติ';

  @override
  String get checkLightAndPanel => 'ไฟและแผงควบคุมใช้งานได้';

  @override
  String get checkLikeNew => 'ใช้งานได้ดีเหมือนตอนซื้อใหม่';

  @override
  String get checkDamage => 'ไม่มีส่วนที่แตก หลวม หรือบิดงอ';

  @override
  String get checkMovingParts =>
      'ปุ่ม ตัวล็อก และชิ้นส่วนที่เคลื่อนไหวใช้งานได้';

  @override
  String get checkUnusualSigns => 'ไม่มีเสียง กลิ่น หรือความร้อนผิดปกติ';

  @override
  String get checkAccessories => 'อุปกรณ์เสริมที่มาด้วยยังใช้งานได้';

  @override
  String get claimTitle => 'ของเสียหรือเปล่า?';

  @override
  String claimRow(String status) {
    return 'เคลมประกัน: $status';
  }

  @override
  String get claimStatusDraft => 'ยังไม่ได้ส่ง';

  @override
  String get claimStatusSubmitted => 'ส่งแล้ว';

  @override
  String get claimStatusResolved => 'เสร็จสิ้น';

  @override
  String get claimStatusRejected => 'ถูกปฏิเสธ';

  @override
  String get claimCoverTitle => 'ยังอยู่ในประกันไหม?';

  @override
  String get claimCoverOwn => 'อยู่ในการรับประกันของสินค้าเอง';

  @override
  String claimReturnOpen(String date) {
    return 'ยังคืนสินค้าได้ถึง $date';
  }

  @override
  String get claimPapersTitle => 'เอกสาร';

  @override
  String get claimPaperHave => 'มีแล้ว';

  @override
  String get claimPaperMissing => 'ยังขาด';

  @override
  String get claimContactTitle => 'ติดต่อ';

  @override
  String claimContactSeller(String retailer) {
    return 'ซื้อที่ $retailer';
  }

  @override
  String get claimFaultTitle => 'อาการเสีย';

  @override
  String get claimFaultHint => 'อธิบายอาการเสียและเกิดขึ้นเมื่อใด';

  @override
  String claimFaultPhotos(int count, int max) {
    return 'รูปอาการเสีย ($count/$max)';
  }

  @override
  String get claimAddPhoto => 'เพิ่มรูป';

  @override
  String get kindFaultPhoto => 'รูปอาการเสีย';

  @override
  String get claimRecordTitle => 'บันทึกการเคลม';

  @override
  String get claimFieldStatus => 'สถานะ';

  @override
  String get claimFieldDate => 'วันที่ส่ง';

  @override
  String get claimFieldReference => 'เลขที่ใบงาน';

  @override
  String get claimFollowUp => 'เตือนให้ฉันติดตาม';

  @override
  String get claimFollowUpDate => 'วันที่เตือน';

  @override
  String get claimFollowUpTitle => 'ติดตามการเคลมประกัน';

  @override
  String get claimMarkSent => 'ทำเครื่องหมายว่าส่งแล้ว';

  @override
  String get claimSaved => 'บันทึกแล้ว';

  @override
  String get claimClosedSnack => 'ปิดการเคลมแล้ว';

  @override
  String get claimDelete => 'ลบการเคลม';

  @override
  String get claimDeleteConfirm => 'ลบการเคลมนี้และรูปอาการเสียหรือไม่?';

  @override
  String claimCheckFailed(String text) {
    return 'มีปัญหา: $text';
  }

  @override
  String get claimPackTitle => 'เอกสารเคลมประกัน';

  @override
  String get claimPackAction => 'ส่งออกเอกสาร';

  @override
  String get claimPackMainWarranty => 'การรับประกันหลัก';

  @override
  String get claimPackWarning =>
      'ไฟล์นี้มีหมายเลขซีเรียล ใบเสร็จ และรูปอาการเสียของคุณ โปรดแชร์ให้ผู้ผลิตหรือร้านค้าเท่านั้น';

  @override
  String get claimPackSave => 'บันทึกลงอุปกรณ์';

  @override
  String get claimLookup => 'ตรวจสอบการรับประกันบนเว็บไซต์ผู้ผลิต';

  @override
  String get claimLookupHint => 'ระบบจะคัดลอกหมายเลขซีเรียลให้คุณ';

  @override
  String get serviceTitle => 'ประวัติการซ่อม';

  @override
  String serviceRow(int count) {
    return 'ประวัติการซ่อม ($count)';
  }

  @override
  String get serviceEmptyTitle => 'ยังไม่มีการซ่อม';

  @override
  String get serviceEmptyBody =>
      'บันทึกการซ่อมเพื่อเก็บวันที่ ค่าใช้จ่าย และใบเสร็จไว้กับรายการสิ่งของนี้';

  @override
  String get repairTitle => 'การซ่อม';

  @override
  String get repairAdd => 'เพิ่มการซ่อม';

  @override
  String get repairFieldDate => 'วันที่ซ่อม';

  @override
  String get repairFieldDescription => 'ทำอะไรไปบ้าง';

  @override
  String get repairDescriptionHint => 'เช่น เปลี่ยนแผงจ่ายไฟ';

  @override
  String get repairErrDescription => 'โปรดอธิบายสิ่งที่ทำ';

  @override
  String get repairMoreDetails => 'เพิ่มรายละเอียด';

  @override
  String get repairFieldProvider => 'ซ่อมโดย';

  @override
  String get repairFieldCost => 'ค่าใช้จ่าย';

  @override
  String get repairFieldWarrantyEnd => 'รับประกันงานซ่อมถึง';

  @override
  String get repairErrWarrantyEnd => 'ต้องไม่ก่อนวันที่ซ่อม';

  @override
  String repairWarrantyUntil(String date) {
    return 'รับประกันงานซ่อมถึง $date';
  }

  @override
  String repairBillsCount(int count, int max) {
    return '$count จาก $max';
  }

  @override
  String get repairAddBill => 'เพิ่มใบเสร็จ';

  @override
  String get repairSaved => 'บันทึกการซ่อมแล้ว';

  @override
  String get repairDelete => 'ลบการซ่อม';

  @override
  String get repairDeleteConfirm => 'ลบการซ่อมนี้และใบเสร็จของมันหรือไม่';

  @override
  String get claimRecordRepairTitle => 'บันทึกการซ่อมไหม';

  @override
  String get claimRecordRepairBody =>
      'เก็บวันที่ ค่าใช้จ่าย และใบเสร็จของการซ่อมนี้ไว้กับรายการสิ่งของ';

  @override
  String get claimRecordRepairSkip => 'ไว้ทีหลัง';

  @override
  String get notifRepairTitle => 'การรับประกันงานซ่อมใกล้หมด';

  @override
  String get notifRepairTitleToday => 'การรับประกันงานซ่อมหมดวันนี้';

  @override
  String notifRepairBody(String item, String date) {
    return '$item: งานซ่อมรับประกันถึง $date';
  }

  @override
  String get repairRemindPro => 'รับการเตือนด้วย Premium';

  @override
  String get benefitMaintenance => 'แผนบำรุงรักษาไม่จำกัด';

  @override
  String get maintTitle => 'การบำรุงรักษา';

  @override
  String maintRow(int count) {
    return 'การบำรุงรักษา ($count)';
  }

  @override
  String get maintSuggestRow => 'ดูสิ่งที่ควรทำเป็นประจำ';

  @override
  String get maintSuggestHint => 'คำแนะนำ – คุณเปลี่ยนได้';

  @override
  String get maintAdd => 'เพิ่ม';

  @override
  String get maintAddOwn => 'เพิ่มงานอื่น';

  @override
  String maintAdded(String title) {
    return 'เพิ่ม $title แล้ว';
  }

  @override
  String get maintEmptyTitle => 'ยังไม่มีแผนบำรุงรักษา';

  @override
  String get maintEmptyBody =>
      'เพิ่มงานที่ทำซ้ำ เช่น การทำความสะอาดหรือการตรวจ';

  @override
  String get maintRecordDate => 'วันที่ทำ';

  @override
  String get maintRecordPlace => 'ผู้ดำเนินการ';

  @override
  String get maintRecordDelete => 'ลบบันทึกการบำรุงรักษา';

  @override
  String get maintRecordDeleteConfirm =>
      'ลบบันทึกการบำรุงรักษานี้ไหม แผนจะยังอยู่';

  @override
  String get taskAcFilter => 'ล้างแผ่นกรองอากาศ';

  @override
  String get taskAcService => 'ล้างแอร์ทั้งระบบ';

  @override
  String get taskWaterFilter => 'เปลี่ยนไส้กรองน้ำ';

  @override
  String get taskWaterTank => 'ล้างถังน้ำ';

  @override
  String get taskWasherDrum => 'ล้างถังซัก';

  @override
  String get taskWasherFilter => 'ล้างตัวกรองน้ำทิ้ง';

  @override
  String get taskFridgeSeal => 'ทำความสะอาดขอบยางประตู';

  @override
  String get taskFridgeCoil => 'ทำความสะอาดคอยล์ร้อน';

  @override
  String get taskTyres => 'ตรวจยางรถ';

  @override
  String get taskVehicleService => 'เช็กระยะรถตามกำหนด';

  @override
  String get taskLaptopVents => 'ทำความสะอาดช่องระบายความร้อน';

  @override
  String get calendarAdd => 'เพิ่มลงในปฏิทิน';

  @override
  String calendarEventTitle(String item) {
    return '$item: หมดประกัน';
  }

  @override
  String calendarTaskTitle(String item, String task) {
    return '$item: $task';
  }

  @override
  String get notifAutoBackupTitle => 'การสำรองข้อมูลอัตโนมัติไม่ทำงาน';

  @override
  String get notifAutoBackupBodyAction =>
      'เปิดแอปเพื่อเลือกโฟลเดอร์สำรองข้อมูลอีกครั้ง หรือป้อนรหัสผ่านสำรองข้อมูล';

  @override
  String get notifAutoBackupBodyWaiting =>
      'ไม่สามารถบันทึกข้อมูลสำรองได้มา 3 วันแล้ว เปิดแอปเพื่อตรวจสอบโฟลเดอร์สำรองข้อมูล';

  @override
  String get benefitAutoBackup => 'สำรองข้อมูลอัตโนมัติ เก็บไว้หลายเวอร์ชัน';

  @override
  String get autoBackupTitle => 'สำรองข้อมูลอัตโนมัติ';

  @override
  String get autoBackupRowOff => 'บันทึกข้อมูลสำรองเองลงในโฟลเดอร์ที่คุณเลือก';

  @override
  String get autoBackupRowPaused => 'หยุดชั่วคราว';

  @override
  String get autoBackupRowNotWorking => 'ไม่ทำงาน';

  @override
  String get autoBackupIntro =>
      'Smart Warranty จะบันทึกข้อมูลสำรองที่เข้ารหัสลงในโฟลเดอร์ที่คุณเลือก ทุกวันหรือทุกสัปดาห์ เมื่อข้อมูลของคุณมีการเปลี่ยนแปลง ไม่มีใครเปิดไฟล์ได้หากไม่มีรหัสผ่านของคุณ';

  @override
  String get autoBackupPausedTitle => 'หยุดชั่วคราวหลังรีเซ็ตคีย์เข้ารหัส';

  @override
  String get autoBackupPausedBody =>
      'ข้อมูลสำรองที่มีอยู่ในโฟลเดอร์ยังเก็บรูปภาพและใบเสร็จของคุณไว้ หากต้องการใช้ ให้กู้คืนก่อน เพราะข้อมูลสำรองใหม่จะเข้ามาแทนที่ของเก่า';

  @override
  String get autoBackupResume => 'สำรองข้อมูลต่อ';

  @override
  String get autoBackupNoPremiumTitle =>
      'หยุดชั่วคราวเพราะ Premium สิ้นสุดแล้ว';

  @override
  String get autoBackupNoPremiumBody =>
      'โฟลเดอร์ รหัสผ่าน และข้อมูลสำรองที่บันทึกไว้ยังคงอยู่ การสำรองข้อมูลอัตโนมัติจะกลับมาทำงานเมื่อคุณต่ออายุ Premium';

  @override
  String get autoBackupFolderLostTitle => 'เข้าถึงโฟลเดอร์สำรองข้อมูลไม่ได้';

  @override
  String get autoBackupFolderLostBody =>
      'แอปไม่มีสิทธิ์เข้าถึงโฟลเดอร์แล้ว หรือโฟลเดอร์ถูกลบไป โปรดเลือกโฟลเดอร์อีกครั้ง รหัสผ่านของคุณยังคงเดิม';

  @override
  String get autoBackupKeyLostTitle => 'ตั้งรหัสผ่านสำรองข้อมูลอีกครั้ง';

  @override
  String get autoBackupKeyLostBody =>
      'โทรศัพท์เครื่องนี้ไม่ได้เก็บคีย์ของการสำรองข้อมูลอัตโนมัติไว้แล้ว โปรดตั้งรหัสผ่านอีกครั้งเพื่อดำเนินการต่อ';

  @override
  String get autoBackupFailingBody =>
      'บันทึกข้อมูลสำรองไม่ได้มาหลายวันแล้ว โปรดตรวจสอบว่าโฟลเดอร์ยังอยู่และมีพื้นที่ว่าง แล้วสำรองข้อมูลตอนนี้';

  @override
  String get autoBackupRetrying =>
      'บันทึกข้อมูลสำรองครั้งล่าสุดไม่ได้ แอปจะลองใหม่เอง';

  @override
  String get autoBackupOnDeviceTitle =>
      'ข้อมูลสำรองอยู่ในโทรศัพท์เครื่องนี้เอง';

  @override
  String get autoBackupOnDeviceBody =>
      'หากโทรศัพท์หายหรือเสีย ข้อมูลสำรองจะหายไปด้วย โปรดเลือกโฟลเดอร์ในการ์ดหน่วยความจำ หรือโฟลเดอร์ที่แอปอื่นซิงค์ขึ้นคลาวด์ หรือบันทึกข้อมูลสำรองไว้ที่อื่นเป็นครั้งคราว';

  @override
  String autoBackupVersions(int count) {
    return 'ข้อมูลสำรอง $count ชุดในโฟลเดอร์';
  }

  @override
  String get autoBackupNow => 'สำรองข้อมูลตอนนี้';

  @override
  String get autoBackupRunning => 'กำลังสำรองข้อมูล…';

  @override
  String get autoBackupSaved => 'บันทึกข้อมูลสำรองแล้ว';

  @override
  String get autoBackupUpToDate => 'เป็นข้อมูลล่าสุดอยู่แล้ว';

  @override
  String get autoBackupBusy =>
      'มีการสำรองข้อมูลหรือการกู้คืนอื่นกำลังทำงานอยู่ โปรดลองอีกครั้งในอีกสักครู่';

  @override
  String get autoBackupFailed => 'บันทึกข้อมูลสำรองไม่ได้';

  @override
  String get autoBackupOptions => 'กำหนดเวลาและเนื้อหา';

  @override
  String get autoBackupFrequency => 'ความถี่';

  @override
  String get autoBackupDaily => 'ทุกวัน';

  @override
  String get autoBackupWeekly => 'ทุกสัปดาห์';

  @override
  String get autoBackupKeep => 'จำนวนข้อมูลสำรองที่เก็บไว้';

  @override
  String autoBackupKeepEstimate(String size, int count) {
    return 'ประมาณ $size ต่อชุด × $count ชุด';
  }

  @override
  String get autoBackupFolderSection => 'โฟลเดอร์และรหัสผ่าน';

  @override
  String get autoBackupFolder => 'โฟลเดอร์';

  @override
  String get autoBackupChangeFolderTitle => 'เปลี่ยนโฟลเดอร์ใช่ไหม';

  @override
  String get autoBackupChangeFolderBody =>
      'ข้อมูลสำรองในโฟลเดอร์ปัจจุบันจะยังอยู่ที่เดิม แอปจะบันทึกข้อมูลสำรองฉบับเต็มลงในโฟลเดอร์ใหม่';

  @override
  String get autoBackupChooseFolder => 'เลือกโฟลเดอร์';

  @override
  String get autoBackupCheckPassword => 'ตรวจสอบรหัสผ่าน';

  @override
  String get autoBackupCheckRight => 'รหัสผ่านถูกต้อง';

  @override
  String get autoBackupCheckWrong => 'นี่ไม่ใช่รหัสผ่านสำรองข้อมูล';

  @override
  String get autoBackupChangePassword => 'เปลี่ยนรหัสผ่าน';

  @override
  String get autoBackupChangePasswordNote =>
      'รหัสผ่านใหม่ใช้กับข้อมูลสำรองที่สร้างนับจากนี้ ส่วนข้อมูลสำรองที่อยู่ในโฟลเดอร์แล้วยังเปิดด้วยรหัสผ่านเดิม';

  @override
  String get autoBackupPasswordChanged => 'เปลี่ยนรหัสผ่านแล้ว';

  @override
  String get autoBackupOffTitle => 'ปิดการสำรองข้อมูลอัตโนมัติใช่ไหม';

  @override
  String get autoBackupOffBody =>
      'ข้อมูลสำรองที่บันทึกไว้จะยังอยู่ในโฟลเดอร์ หากต้องการเปิดอีกครั้ง คุณจะต้องตั้งรหัสผ่านและเลือกโฟลเดอร์ใหม่';

  @override
  String get autoBackupOffConfirm => 'ปิด';

  @override
  String get autoBackupFolderHeading => 'เลือกที่เก็บข้อมูลสำรอง';

  @override
  String get autoBackupFolderHintOwn =>
      'สร้างหรือเลือกโฟลเดอร์แยกต่างหาก เช่น Documents/SmartWarranty';

  @override
  String get autoBackupFolderHintSafe =>
      'เพื่อความปลอดภัยหากโทรศัพท์หาย โปรดเลือกโฟลเดอร์ในการ์ดหน่วยความจำ หรือโฟลเดอร์ที่แอปอื่นซิงค์ขึ้นคลาวด์';

  @override
  String get backupBannerBodyOnDevice =>
      'ข้อมูลสำรองอัตโนมัติถูกบันทึกไว้ในโทรศัพท์เครื่องนี้ โปรดบันทึกข้อมูลสำรองอีกชุดไว้ที่อื่น';

  @override
  String get autoBackupNoticeBody =>
      'จะไม่มีการบันทึกข้อมูลสำรองใหม่จนกว่าคุณจะเข้ามาดู';

  @override
  String get autoBackupInvite => 'เปิดการสำรองข้อมูลอัตโนมัติ';

  @override
  String get diagnosticsAutoBackupError =>
      'ข้อผิดพลาดของการสำรองข้อมูลอัตโนมัติ';

  @override
  String get ownershipTitle => 'ต้นทุนการเป็นเจ้าของ';

  @override
  String get ownershipLocked =>
      'ดูว่าของของคุณมีค่าใช้จ่ายจริงเท่าไรด้วย Premium';

  @override
  String get ownershipOpen => 'ดูรายละเอียด';

  @override
  String get ownershipSpent => 'ใช้จ่ายทั้งหมด';

  @override
  String get ownershipPurchase => 'การซื้อ';

  @override
  String ownershipPerYear(String amount) {
    return '$amount ต่อปี';
  }

  @override
  String get ownershipByYear => 'ค่าใช้จ่ายตามปี';

  @override
  String get ownershipByCategory => 'ค่าใช้จ่ายตามหมวดหมู่';

  @override
  String get ownershipNoDate => 'ไม่มีวันที่';

  @override
  String ownershipCovered(String percent) {
    return '$percent ของมูลค่าซื้อยังอยู่ในประกัน';
  }

  @override
  String get ownershipItems => 'รายการตามค่าใช้จ่ายต่อปี';

  @override
  String get ownershipEstimate => 'มูลค่าปัจจุบันโดยประมาณ';

  @override
  String get ownershipEstimateNote =>
      'ค่าประมาณที่ลดราคาซื้อลงเท่าๆ กันตลอดอายุการใช้งานของหมวดหมู่ ไม่ใช่การประเมินราคา';

  @override
  String ownershipUndated(String items) {
    return 'ไม่ได้ประมาณ $items ที่ไม่มีวันที่ซื้อ';
  }

  @override
  String get ownershipLifetimes => 'อายุการใช้งานของสิ่งของ';

  @override
  String ownershipYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ปี',
    );
    return '$_temp0';
  }

  @override
  String ownershipRepairShare(String percent) {
    return 'ค่าซ่อมคิดเป็น $percent ของราคาซื้อแล้ว ลองเทียบกับราคาของใหม่';
  }

  @override
  String get benefitOwnership =>
      'ต้นทุนการเป็นเจ้าของ: การซ่อม การบำรุงรักษา และมูลค่า';
}
