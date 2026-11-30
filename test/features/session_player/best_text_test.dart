import 'package:flutter_test/flutter_test.dart';
import 'package:legon_lift/data/models/models.dart';
import 'package:legon_lift/features/session_player/summary_screen.dart';

import 'player_harness.dart';

void main() {
  late PlayerHarness h;

  tearDown(() => h.dispose());

  test('new bests name the set, not just a weight the user never lifted', () async {
    h = await PlayerHarness.start(plan: Plans.firstMain(1));
    final c = await h.open();
    await c.logSet(weightKg: 27, reps: 12);
    await c.endWorkout(save: true);
    final s = h.session;
    final set = s.allSets.firstWhere((x) => x.countsAsWork);
    PersonalRecord pr(PrType type, double value) => PersonalRecord(
      exerciseId: set.exerciseId,
      type: type,
      value: value,
      setLogId: set.id,
      achievedAt: DateTime(2026),
    );

    expect(bestText(s, pr(PrType.bestVolume, 324)), 'Best set: 27 kg × 12 reps (324 kg lifted)');
    expect(bestText(s, pr(PrType.maxWeight, 27)), 'Heaviest yet: 27 kg × 12 reps');
    expect(bestText(s, pr(PrType.e1rm, 37.8)), '27 kg × 12 reps: about 38 kg for 1 rep');
    expect(
      bestText(
        s,
        PersonalRecord(
          exerciseId: 'x',
          type: PrType.bestVolume,
          value: 324,
          setLogId: 'gone',
          achievedAt: DateTime(2026),
        ),
      ),
      'Most lifted in one set: 324 kg (weight × reps)',
    );
    // Dumbbell records hold both dumbbells; the 1-rep estimate is shown per dumbbell, like the log.
    final raise = h.app.catalog.exercises.firstWhere(
      (e) => e.loadType == LoadType.dumbbell && (e.dumbbellCount ?? 1) == 2,
    );
    expect(bestText(s, pr(PrType.e1rm, 21.3), raise), '27 kg × 12 reps: about 11 kg each for 1 rep');
  });
}
