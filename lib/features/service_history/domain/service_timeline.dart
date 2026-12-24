import 'claim.dart';
import 'maintenance_record.dart';
import 'repair.dart';

/// One line of an item's service history.
sealed class ServiceEntry {
  const ServiceEntry();

  DateTime get date;
  DateTime get createdAt;
}

class RepairEntry extends ServiceEntry {
  const RepairEntry(this.repair);

  final Repair repair;

  @override
  DateTime get date => repair.date;

  @override
  DateTime get createdAt => repair.createdAt;
}

class ClaimEntry extends ServiceEntry {
  const ClaimEntry(this.claim);

  final Claim claim;

  @override
  DateTime get date => claim.date;

  @override
  DateTime get createdAt => claim.createdAt;
}

class MaintenanceEntry extends ServiceEntry {
  const MaintenanceEntry(this.record);

  final MaintenanceRecord record;

  @override
  DateTime get date => record.date;

  @override
  DateTime get createdAt => record.createdAt;
}

/// Repairs, finished maintenance and closed claims, newest first. The open claim stays on the
/// "Something broke?" page.
List<ServiceEntry> serviceTimeline(
  Iterable<Repair> repairs,
  Iterable<Claim> claims, [
  Iterable<MaintenanceRecord> maintenance = const [],
]) =>
    <ServiceEntry>[
      for (final r in repairs) RepairEntry(r),
      for (final m in maintenance) MaintenanceEntry(m),
      for (final c in claims)
        if (!c.isOpen) ClaimEntry(c),
    ]..sort((a, b) {
      final byDay = b.date.compareTo(a.date);
      return byDay != 0 ? byDay : b.createdAt.compareTo(a.createdAt);
    });
