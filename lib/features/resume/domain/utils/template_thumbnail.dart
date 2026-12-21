const String _siteUrl = 'https://www.ajiriwa.net';

/// Where a CV template's preview image lives.
///
/// The server stores it as a path from the site root (`thumbnails/modern.webp`), or leaves it
/// empty, in which case the file is named after the template's slug.
String resolveTemplateThumbnail(String? thumbnail, String slug) {
  final value = (thumbnail ?? '').trim();
  if (value.startsWith('http://') || value.startsWith('https://')) return value;
  if (value.isNotEmpty) return '$_siteUrl/${value.replaceFirst(RegExp(r'^/+'), '')}';
  return slug.isEmpty ? '' : '$_siteUrl/thumbnails/$slug.webp';
}
