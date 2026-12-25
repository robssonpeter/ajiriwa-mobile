import 'user.dart';

/// How the app names and pictures the person: from the profile they are using (its first name and CV
/// photo), falling back to the account. The account name is a username ("robssonparker").
extension UserDisplay on User {
  Map<String, dynamic>? get selectedProfile {
    final list = candidates;
    if (list == null || list.isEmpty) return null;
    for (final c in list) {
      if (c['id'] == selectedCandidateId) return c;
    }
    return list.first;
  }

  String get displayFirstName {
    final first = '${selectedProfile?['first_name'] ?? ''}'.trim();
    if (first.isNotEmpty) return first;
    final label = '${selectedProfile?['label'] ?? ''}'.trim();
    if (label.isNotEmpty && !label.startsWith('CV #')) return label.split(' ').first;
    return name.trim().split(' ').first;
  }

  String get displayFullName {
    final label = '${selectedProfile?['label'] ?? ''}'.trim();
    return label.isNotEmpty && !label.startsWith('CV #') ? label : name;
  }

  String? get displayPhotoUrl {
    final own = photoUrl;
    if (own != null && own.isNotEmpty && !own.contains('ui-avatars.com')) return own;
    final cv = '${selectedProfile?['photo_url'] ?? ''}'.trim();
    return cv.isEmpty ? null : cv;
  }

  /// What tells the profiles apart: the title ("Business Manager/ System Developer"), else the name.
  String? get selectedProfileTitle {
    final title = '${selectedProfile?['title'] ?? ''}'.trim();
    return title.isNotEmpty ? title : null;
  }
}
