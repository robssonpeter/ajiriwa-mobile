/// Store screenshots only (`--dart-define=SCREENSHOT_DEMO=true`): real employers' names and logos
/// in API answers are swapped for neutral demo employers, so store images show no third-party brand
/// without permission (and no fake vacancies are published on the live site to get them).
/// Normal builds never include it: [screenshotDemo] is a compile-time false.
const bool screenshotDemo = bool.fromEnvironment('SCREENSHOT_DEMO');

/// Longest names first, so "Wellworth Collection Hospitality" wins over "Wellworth".
const _names = <String, String>{
  'Showorld Optoelectronic Tanzania Co., Ltd.': 'Nuru Media Ltd',
  'Showorld Optoelectronic Tanzania': 'Nuru Media',
  'Wellworth Collection Hospitality': 'Bahari Hospitality Group',
  'Wellworth Hospitality Group': 'Bahari Hospitality Group',
  'wellworthgroup.com': 'baharihospitality.example',
  'Wellworth': 'Bahari',
  'Pragya Solutions': 'Kilele Consulting',
  'People Project': 'Mwanga Partners',
  'SAOLA COMPANY LIMITED': 'Tumaini Health Ltd',
  'Benter Group Limited': 'Upendo Group Ltd',
  'Davinton Holdings Company Limited': 'Safari Holdings Ltd',
  'SkyConnect | SasaRide': 'Msafiri Mobility',
  'Chitan Roller Shutter Door': 'Imara Industries',
  'ATARA Limited': 'Neema Hotels Ltd',
  'EM Hospital': 'Afya Plus Hospital',
  'Concord AI': 'Kesho Tech',
  'Tabono': 'Jua Energy',
};

/// Rewrites a decoded JSON answer for screenshots.
dynamic demoize(dynamic node, [String? key]) {
  if (node is Map) {
    // Keep Map<String, dynamic>: the models cast to it.
    return node.map<String, dynamic>((k, v) {
      final name = k.toString();
      // No third-party logos: the app falls back to its letter tile.
      if (name.toLowerCase().contains('logo') && v is String) return MapEntry(name, null);
      return MapEntry(name, demoize(v, name));
    });
  }
  if (node is List) return node.map<dynamic>((e) => demoize(e)).toList();
  if (node is String) {
    var s = node;
    final keys = _names.keys.toList()..sort((a, b) => b.length.compareTo(a.length));
    for (final k in keys) {
      s = s.replaceAll(k, _names[k]!);
    }
    return s;
  }
  return node;
}
