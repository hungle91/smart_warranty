/// A downloaded file as stored, so it can be verified again on every read.
class SupportCacheEntry {
  const SupportCacheEntry({
    required this.bytes,
    required this.signature,
    required this.etag,
    required this.fetchedAt,
  });

  final List<int> bytes;
  final List<int> signature;
  final String? etag;
  final DateTime fetchedAt;
}

abstract interface class SupportCache {
  Future<SupportCacheEntry?> read(String country);
  Future<void> write(String country, SupportCacheEntry entry);
}

sealed class SupportFetch {
  const SupportFetch();
}

class Fetched extends SupportFetch {
  const Fetched({required this.bytes, required this.signature, this.etag});

  final List<int> bytes;
  final List<int> signature;
  final String? etag;
}

class NotModified extends SupportFetch {
  const NotModified();
}

class NotPublished extends SupportFetch {
  const NotPublished();
}

class FetchFailed extends SupportFetch {
  const FetchFailed();
}

abstract interface class SupportFetcher {
  Future<SupportFetch> fetch(String country, {String? etag});
}

typedef SignatureCheck = Future<bool> Function(
  List<int> data,
  List<int> signature,
);
