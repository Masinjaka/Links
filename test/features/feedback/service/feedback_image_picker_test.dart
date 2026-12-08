import 'package:flutter_test/flutter_test.dart';
import 'package:linkvault/features/feedback/service/feedback_image_picker.dart';

void main() {
  test('keeps the MIME types an upload control asks for', () {
    expect(
      FeedbackImagePicker.mimeTypesFor(['image/png, image/jpeg', '.gif']),
      ['image/png', 'image/jpeg'],
    );
  });

  test('falls back to images when the control names none', () {
    expect(FeedbackImagePicker.mimeTypesFor(const []), ['image/*']);
    expect(FeedbackImagePicker.mimeTypesFor(['.png', '']), ['image/*']);
  });
}
