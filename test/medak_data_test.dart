import 'package:flutter_test/flutter_test.dart';
import 'package:mana_medak_gramina_upadhi/data/medak_data.dart';

void main() {
  test('medakGPs matches exact PDF totals for FY 2026-27', () {
    expect(medakMandals.length, 21);
    expect(medakGPs.keys.toSet(), medakMandals.toSet());

    var gpCount = 0;
    var totalJC = 0;
    var reported = 0;
    var persondays = 0;

    for (final mandal in medakMandals) {
      final list = medakGPs[mandal]!;
      gpCount += list.length;
      for (final gp in list) {
        totalJC += gp['totalJC'] as int;
        reported += gp['reported'] as int;
        persondays += gp['persondays'] as int;
      }
    }

    expect(gpCount, 492);
    expect(totalJC, 166856);
    expect(reported, 61634);
    expect(persondays, 1577398);
  });
}
