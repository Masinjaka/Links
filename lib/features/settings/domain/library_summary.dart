/// How much is in the library, for the top of Settings.
class LibrarySummary {
  const LibrarySummary({
    this.links = 0,
    this.collections = 0,
    this.tags = 0,
    this.archived = 0,
  });

  /// Links in the library (inbox and active, not archived or trashed).
  final int links;

  /// Collections that aren't archived.
  final int collections;

  /// Distinct tag names across links and collections.
  final int tags;

  /// Archived links and collections together.
  final int archived;
}
