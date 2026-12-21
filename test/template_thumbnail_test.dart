import 'package:ajiriwa/features/resume/data/models/resume_data_model.dart';
import 'package:ajiriwa/features/resume/domain/utils/template_thumbnail.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveTemplateThumbnail', () {
    test('uses the slug when the server has no thumbnail', () {
      expect(resolveTemplateThumbnail(null, 'modern'), 'https://www.ajiriwa.net/thumbnails/modern.webp');
      expect(resolveTemplateThumbnail('  ', 'nordic'), 'https://www.ajiriwa.net/thumbnails/nordic.webp');
    });

    test('treats a stored path as relative to the site root', () {
      expect(resolveTemplateThumbnail('thumbnails/apex.webp', 'apex'), 'https://www.ajiriwa.net/thumbnails/apex.webp');
      expect(resolveTemplateThumbnail('/thumbnails/apex.webp', 'apex'), 'https://www.ajiriwa.net/thumbnails/apex.webp');
    });

    test('keeps a full URL as it is', () {
      expect(resolveTemplateThumbnail('https://cdn.example.com/a.png', 'x'), 'https://cdn.example.com/a.png');
    });
  });

  test('the resume model keeps the templates the server sends', () {
    final model = ResumeDataModel.fromJson({
      'template': <String, dynamic>{'slug': 'material'},
      'candidate': <String, dynamic>{},
      'sections': <String, dynamic>{},
      'candidateOptions': <Map<String, dynamic>>[],
      'selectedCandidateId': 1,
      'templates': [
        {'id': 1, 'name': 'Material', 'slug': 'material', 'thumbnail': null, 'owned': true},
      ],
    });

    expect(model.templates.single['slug'], 'material');
  });
}
