import 'package:linkvault/features/add_link/domain/normalized_url.dart';

class CsvBookmark {
  const CsvBookmark({
    required this.url,
    required this.title,
    required this.description,
    required this.tags,
    required this.archived,
  });

  final NormalizedUrl url;
  final String title;
  final String description;
  final List<String> tags;
  final bool archived;
}
