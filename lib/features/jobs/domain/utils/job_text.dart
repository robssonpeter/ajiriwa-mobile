/// The address of a job on the website, which is what a shared link opens.
String jobShareUrl(String slug) => 'https://www.ajiriwa.net/view-job/$slug';

/// The message sent when someone shares a job (for example on WhatsApp).
String jobShareText({required String title, String? company, required String slug}) {
  final at = (company == null || company.trim().isEmpty) ? '' : ' at ${company.trim()}';
  return '$title$at\n${jobShareUrl(slug)}';
}

/// Removes the job title from the top of a description when the advert repeats it, since the
/// page already shows the title just above. Anything that is not exactly the title is kept.
String stripLeadingTitle(String html, String title) {
  final plain = title.trim();
  if (plain.isEmpty) return html;

  final escaped = RegExp.escape(plain).replaceAll(RegExp(r'\s+'), r'\s+');
  final leading = RegExp(
    r'^\s*<(h[1-6]|p|div)[^>]*>\s*(?:<(?:strong|b|span)[^>]*>\s*)*' + escaped + r'\s*(?:</(?:strong|b|span)>\s*)*</\1>\s*',
    caseSensitive: false,
  );
  return html.replaceFirst(leading, '');
}
