class RiskResult {
  final int score;
  final String level;
  final List<String> reasons;

  RiskResult({
    required this.score,
    required this.level,
    required this.reasons,
  });
}

class RiskService {
  // --------------------------------------------------
  // WEBSITE RISK ANALYSIS
  // --------------------------------------------------

  static RiskResult checkWebsite(String url) {
    int score = 0;

    final List<String> reasons = [];

    String lowerUrl = url.trim().toLowerCase();

    // Add protocol if the user didn't enter one.
    if (!lowerUrl.startsWith('http://') &&
        !lowerUrl.startsWith('https://')) {
      lowerUrl = 'https://$lowerUrl';
    }

    // HTTPS check
    if (!lowerUrl.startsWith('https://')) {
      score += 20;

      reasons.add(
        'Website does not use HTTPS.',
      );
    }

    // Suspicious words
    final suspiciousWords = [
      'login',
      'verify',
      'account',
      'secure',
      'bank',
      'update',
      'free',
      'winner',
      'prize',
      'password',
    ];

    for (final word in suspiciousWords) {
      if (lowerUrl.contains(word)) {
        score += 10;

        reasons.add(
          'URL contains suspicious keyword: "$word".',
        );
      }
    }

    // Very long URL
    if (lowerUrl.length > 100) {
      score += 15;

      reasons.add(
        'URL is unusually long.',
      );
    }

    // IP address instead of domain
    final ipPattern = RegExp(
      r'^https?:\/\/'
      r'(\d{1,3}\.){3}\d{1,3}',
    );

    if (ipPattern.hasMatch(lowerUrl)) {
      score += 25;

      reasons.add(
        'Website uses an IP address instead of a normal domain.',
      );
    }

    // Count hyphens
    final hyphenCount =
        '-'.allMatches(lowerUrl).length;

    if (hyphenCount >= 3) {
      score += 10;

      reasons.add(
        'URL contains many hyphens.',
      );
    }

    // Count suspicious separators
    final atCount =
        '@'.allMatches(lowerUrl).length;

    if (atCount > 0) {
      score += 20;

      reasons.add(
        'URL contains the @ symbol, which can hide the real destination.',
      );
    }

    // Multiple subdomains
    try {
      final uri = Uri.parse(lowerUrl);
      final host = uri.host;

      final dotCount =
          '.'.allMatches(host).length;

      if (dotCount >= 3) {
        score += 10;

        reasons.add(
          'Website uses multiple subdomains.',
        );
      }
    } catch (_) {
      score += 20;

      reasons.add(
        'Website URL format appears invalid.',
      );
    }

    // Maximum score
    if (score > 100) {
      score = 100;
    }

    return _createResult(
      score,
      reasons,
    );
  }

  // --------------------------------------------------
  // PHONE NUMBER RISK ANALYSIS
  // --------------------------------------------------

  static RiskResult checkPhoneNumber(String phone) {
    int score = 0;

    final List<String> reasons = [];

    final cleanedPhone = phone
        .replaceAll(' ', '')
        .replaceAll('-', '')
        .replaceAll('(', '')
        .replaceAll(')', '');

    final numberWithoutPlus =
        cleanedPhone.startsWith('+')
            ? cleanedPhone.substring(1)
            : cleanedPhone;

    if (numberWithoutPlus.length < 10) {
      score += 30;

      reasons.add(
        'Phone number appears too short.',
      );
    }

    if (numberWithoutPlus.length > 15) {
      score += 20;

      reasons.add(
        'Phone number appears unusually long.',
      );
    }

    if (int.tryParse(numberWithoutPlus) == null) {
      score += 30;

      reasons.add(
        'Phone number contains invalid characters.',
      );
    }

    if (cleanedPhone.contains('0000')) {
      score += 15;

      reasons.add(
        'Phone number contains a suspicious repeated pattern.',
      );
    }

    if (cleanedPhone.contains('1234')) {
      score += 10;

      reasons.add(
        'Phone number contains a commonly used sequential pattern.',
      );
    }

    if (score > 100) {
      score = 100;
    }

    return _createResult(
      score,
      reasons,
    );
  }

  // --------------------------------------------------
  // CREATE FINAL RESULT
  // --------------------------------------------------

  static RiskResult _createResult(
    int score,
    List<String> reasons,
  ) {
    String level;

    if (score >= 60) {
      level = 'HIGH RISK';
    } else if (score >= 30) {
      level = 'MEDIUM RISK';
    } else {
      level = 'LOW RISK';
    }

    return RiskResult(
      score: score,
      level: level,
      reasons: reasons,
    );
  }
}