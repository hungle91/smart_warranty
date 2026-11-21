// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Smart Warranty';

  @override
  String get homeTitle => 'Trang chủ';

  @override
  String get homeEmpty => 'Chưa có đồ dùng nào';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get categoriesAndRooms => 'Danh mục & phòng';

  @override
  String get categoriesTab => 'Danh mục';

  @override
  String get roomsTab => 'Phòng';

  @override
  String get unnamedItem => 'Chưa đặt tên';

  @override
  String get uncategorized => 'Chưa phân loại';

  @override
  String get createNew => '+ Tạo mới';

  @override
  String get searchHint => 'Tìm kiếm';

  @override
  String get noResults => 'Không có kết quả';

  @override
  String get actionRename => 'Đổi tên';

  @override
  String get actionHide => 'Ẩn';

  @override
  String get actionUnhide => 'Hiện';

  @override
  String get actionDelete => 'Xóa';

  @override
  String get actionCancel => 'Hủy';

  @override
  String get actionSave => 'Lưu';

  @override
  String get hiddenBadge => 'Đã ẩn';

  @override
  String get newCategoryTitle => 'Danh mục mới';

  @override
  String get newRoomTitle => 'Phòng mới';

  @override
  String get renameTitle => 'Đổi tên';

  @override
  String get nameLabel => 'Tên';

  @override
  String get errNameRequired => 'Cần nhập tên';

  @override
  String get errNameTooLong => 'Tên tối đa 40 ký tự';

  @override
  String get errNameDuplicate => 'Tên này đã được dùng';

  @override
  String get errGeneric => 'Có lỗi xảy ra. Hãy thử lại.';

  @override
  String deleteTitle(String name) {
    return 'Xóa \"$name\"?';
  }

  @override
  String deleteConfirmBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count đồ sẽ chuyển về Chưa phân loại.',
      zero: 'Không có đồ nào bị ảnh hưởng.',
    );
    return '$_temp0';
  }

  @override
  String get catTelevision => 'Tivi';

  @override
  String get catMobile => 'Điện thoại';

  @override
  String get catLaptop => 'Máy tính';

  @override
  String get catAirConditioner => 'Máy lạnh';

  @override
  String get catWashingMachine => 'Máy giặt';

  @override
  String get catRefrigerator => 'Tủ lạnh';

  @override
  String get catWaterPurifier => 'Máy lọc nước';

  @override
  String get catVehicle => 'Xe';

  @override
  String get catElectrical => 'Điện / inverter';

  @override
  String get catFurniture => 'Nội thất';

  @override
  String get catTools => 'Dụng cụ';

  @override
  String get catJewelry => 'Trang sức';

  @override
  String get catOther => 'Khác';

  @override
  String get roomLiving => 'Phòng khách';

  @override
  String get roomBedroom => 'Phòng ngủ';

  @override
  String get roomKitchen => 'Bếp';

  @override
  String get roomBathroom => 'Phòng tắm';

  @override
  String get roomOffice => 'Phòng làm việc';

  @override
  String get roomGarage => 'Gara';

  @override
  String get roomBalcony => 'Ban công';
}
