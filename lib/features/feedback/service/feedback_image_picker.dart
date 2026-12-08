import 'package:file_selector/file_selector.dart';

/// Picks the images (screenshots) a person attaches to feedback from the
/// web view's upload control, as file URIs the web view can read.
class FeedbackImagePicker {
  const FeedbackImagePicker();

  Future<List<String>> pick({
    required List<String> acceptTypes,
    required bool multiple,
  }) async {
    final group = XTypeGroup(
      label: 'Images',
      mimeTypes: mimeTypesFor(acceptTypes),
    );
    final files = multiple
        ? await openFiles(acceptedTypeGroups: [group])
        : [
            ?await openFile(acceptedTypeGroups: [group]),
          ];
    return [for (final file in files) Uri.file(file.path).toString()];
  }

  /// The MIME types an `<input accept>` asks for, images when it names none.
  static List<String> mimeTypesFor(List<String> acceptTypes) {
    final types = [
      for (final entry in acceptTypes)
        for (final type in entry.split(','))
          if (type.trim().contains('/')) type.trim(),
    ];
    return types.isEmpty ? const ['image/*'] : types;
  }
}
