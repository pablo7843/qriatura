class ShieldService {
  static final List<String> blacklist = [
    "phishing",
    "malware",
    "unsafe",
    "steal",
    "virus",
    "bit.ly",
    "tinyurl",
    "grabify",
    "rickroll",
  ];

  static bool analyze(String url) {
    final lower = url.toLowerCase();

    if (url.isEmpty) return false;
    if (!lower.startsWith("https")) return false;

    for (final bad in blacklist) {
      if (lower.contains(bad)) return false;
    }

    return true;
  }
}
