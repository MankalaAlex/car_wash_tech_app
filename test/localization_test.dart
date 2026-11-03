import 'package:car_wash_technician/app/localization/app_ar.dart';
import 'package:car_wash_technician/app/localization/app_en.dart';
import 'package:flutter_test/flutter_test.dart';

/// Guards the two localization maps against drifting apart.
void main() {
  /// Values that are intentionally identical in both languages:
  /// * `english`  – a language is always written in its own script.
  /// * `address_*` – sample customer address (customer data is never
  ///   translated).
  const Set<String> intentionallyNotArabic = {
    'english',
    'address_line1',
    'address_line2',
  };

  final arabicLetters = RegExp(r'[\u0600-\u06FF]');

  test('English and Arabic define exactly the same keys', () {
    final enKeys = enUS.keys.toSet();
    final arKeys = arSA.keys.toSet();

    expect(
      enKeys.difference(arKeys),
      isEmpty,
      reason: 'Keys present in English but missing in Arabic',
    );
    expect(
      arKeys.difference(enKeys),
      isEmpty,
      reason: 'Keys present in Arabic but missing in English',
    );
  });

  test('No Arabic translation is empty', () {
    final empty = arSA.entries
        .where((e) => e.value.trim().isEmpty)
        .map((e) => e.key)
        .toList();

    expect(empty, isEmpty, reason: 'Empty Arabic values: $empty');
  });

  test('Every Arabic value is actually translated', () {
    final untranslated = arSA.entries
        .where((e) => !intentionallyNotArabic.contains(e.key))
        .where((e) => !arabicLetters.hasMatch(e.value))
        .map((e) => '${e.key} => ${e.value}')
        .toList();

    expect(
      untranslated,
      isEmpty,
      reason: 'Values without Arabic letters: $untranslated',
    );
  });

  test('Translation placeholders are preserved', () {
    final placeholderPattern = RegExp(r'@[A-Za-z_]+');

    for (final entry in enUS.entries) {
      final enPlaceholders =
          placeholderPattern.allMatches(entry.value).map((m) => m[0]).toSet();
      if (enPlaceholders.isEmpty) continue;

      final arValue = arSA[entry.key] ?? '';
      final arPlaceholders =
          placeholderPattern.allMatches(arValue).map((m) => m[0]).toSet();

      expect(
        arPlaceholders,
        equals(enPlaceholders),
        reason: 'Placeholder mismatch for key "${entry.key}"',
      );
    }
  });
}
