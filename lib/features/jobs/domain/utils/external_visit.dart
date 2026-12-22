/// What a person did on an employer's website while the app showed it: which pages, and for how
/// long. It never holds page contents, form entries or cookies, and drops the part of a link after
/// "?" or "#" (those often carry tokens and personal details).
class ExternalVisit {
  final List<VisitedPage> _pages = [];
  final DateTime started;

  ExternalVisit({DateTime? now}) : started = now ?? DateTime.now();

  /// Note that the browser moved to [url]. Repeats of the same page are ignored.
  void navigatedTo(String url, {DateTime? now}) {
    final uri = Uri.tryParse(url);
    if (uri == null || !(uri.scheme == 'http' || uri.scheme == 'https') || uri.host.isEmpty) return;

    final clean = Uri(scheme: uri.scheme, host: uri.host, path: uri.path).toString();
    if (_pages.isNotEmpty && _pages.last.url == clean) return;
    _pages.add(VisitedPage(clean, now ?? DateTime.now()));
  }

  List<VisitedPage> get pages => List.unmodifiable(_pages);

  /// The sites visited, in the order first seen.
  List<String> get hosts {
    final seen = <String>[];
    for (final page in _pages) {
      final host = Uri.parse(page.url).host;
      if (!seen.contains(host)) seen.add(host);
    }
    return seen;
  }

  Duration duration({DateTime? now}) => (now ?? DateTime.now()).difference(started);

  Map<String, dynamic> toJson({DateTime? now}) => {
        'pages': [for (final page in _pages) {'url': page.url, 'at': page.at.toUtc().toIso8601String()}],
        'hosts': hosts,
        'seconds': duration(now: now).inSeconds,
      };
}

class VisitedPage {
  final String url;
  final DateTime at;

  const VisitedPage(this.url, this.at);
}

/// Whether a tapped link should open inside the app (a web page) rather than another app
/// (mail, phone, maps, ...).
bool opensInApp(String url) {
  final uri = Uri.tryParse(url.trim());
  return uri != null && (uri.scheme == 'http' || uri.scheme == 'https') && uri.host.isNotEmpty;
}
