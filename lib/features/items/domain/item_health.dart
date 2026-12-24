/// What an item can still lack, in the order the home page asks for it.
enum MissingInfo { warranty, receipt, photo, serial }

/// How complete the records of every live item are. A serial is counted but
/// does not lower the score: many things in a home have none.
class ItemHealth {
  const ItemHealth({
    this.total = 0,
    this.missingWarranty = 0,
    this.missingReceipt = 0,
    this.missingPhoto = 0,
    this.missingSerial = 0,
    this.incomplete = 0,
  });

  final int total;
  final int missingWarranty;
  final int missingReceipt;
  final int missingPhoto;
  final int missingSerial;

  /// Items without a warranty, a receipt or a photo.
  final int incomplete;

  int countOf(MissingInfo info) => switch (info) {
    MissingInfo.warranty => missingWarranty,
    MissingInfo.receipt => missingReceipt,
    MissingInfo.photo => missingPhoto,
    MissingInfo.serial => missingSerial,
  };

  /// Rounded down, so 100 means that nothing is missing.
  int get percent {
    if (total == 0) return 100;
    final wanted = total * 3;
    final missing = missingWarranty + missingReceipt + missingPhoto;
    return (wanted - missing) * 100 ~/ wanted;
  }

  /// What to ask for first, null once every item is complete.
  MissingInfo? get next => const [
    MissingInfo.warranty,
    MissingInfo.receipt,
    MissingInfo.photo,
  ].where((m) => countOf(m) > 0).firstOrNull;
}
