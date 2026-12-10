import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:smart_warranty/app/shell/wiggle_bell.dart';

const _step = Duration(milliseconds: 40);

Widget _bell({
  int attention = 2,
  bool selected = false,
  bool locked = false,
  bool reduce = false,
}) => MediaQuery(
  data: MediaQueryData(disableAnimations: reduce),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: WiggleBell(
        attention: attention,
        selected: selected,
        locked: locked,
        child: const SizedBox.square(dimension: 24),
      ),
    ),
  ),
);

double _angle(WidgetTester tester) {
  final m = tester.widget<Transform>(find.byKey(WiggleBell.swingKey)).transform;
  return math.atan2(m.entry(1, 0), m.entry(0, 0));
}

/// Pumps [span] in small steps and counts the swings that start in it. A
/// swing passes 0° between its peaks, so only a rest of 3 or more steps ends
/// one.
Future<int> _swings(WidgetTester tester, Duration span) async {
  var swings = 0;
  var still = 3;
  for (var t = Duration.zero; t < span; t += _step) {
    await tester.pump(_step);
    if (_angle(tester).abs() > 1e-6) {
      if (still >= 3) swings++;
      still = 0;
    } else {
      still++;
    }
  }
  return swings;
}

const _cycle = Duration(seconds: 12);

void main() {
  testWidgets('a badge on open swings 3 times, then the bell stays still', (
    tester,
  ) async {
    await tester.pumpWidget(_bell());
    expect(await _swings(tester, _cycle), 3);
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('the first swing waits 600 ms', (tester) async {
    await tester.pumpWidget(_bell());
    await tester.pump(const Duration(milliseconds: 560));
    expect(_angle(tester), 0);
    await tester.pump(const Duration(milliseconds: 60));
    expect(_angle(tester), 0, reason: 'a swing starts on the next frame');
    await tester.pump(const Duration(milliseconds: 60));
    expect(_angle(tester), isNot(0));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('it swings about its top', (tester) async {
    await tester.pumpWidget(_bell());
    expect(
      tester.widget<Transform>(find.byKey(WiggleBell.swingKey)).alignment,
      Alignment.topCenter,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('no badge, no swing', (tester) async {
    await tester.pumpWidget(_bell(attention: 0));
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('a rising badge swings again', (tester) async {
    await tester.pumpWidget(_bell(attention: 0));
    await tester.pump();
    await tester.pumpWidget(_bell(attention: 1));
    expect(await _swings(tester, _cycle), 3);
    await tester.pumpWidget(_bell(attention: 2));
    expect(await _swings(tester, _cycle), 3);
    await tester.pumpWidget(_bell(attention: 1));
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('a rise mid-cycle starts 3 swings over', (tester) async {
    await tester.pumpWidget(_bell());
    expect(await _swings(tester, const Duration(seconds: 2)), 1);
    await tester.pumpWidget(_bell(attention: 3));
    expect(await _swings(tester, _cycle), 3);
  });

  testWidgets('on the Reminders tab it never swings', (tester) async {
    await tester.pumpWidget(_bell(selected: true));
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('picking Reminders mid-cycle stops it', (tester) async {
    await tester.pumpWidget(_bell());
    expect(await _swings(tester, const Duration(seconds: 2)), 1);
    await tester.pumpWidget(_bell(selected: true));
    expect(_angle(tester), 0);
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('a rise seen on Reminders is not kept for later', (tester) async {
    await tester.pumpWidget(_bell(selected: true));
    await tester.pumpWidget(_bell(attention: 3, selected: true));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpWidget(_bell(attention: 3));
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('Reduce motion: no swing', (tester) async {
    await tester.pumpWidget(_bell(reduce: true));
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('Reduce motion turned on mid-swing stops at 0°', (tester) async {
    await tester.pumpWidget(_bell());
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 60));
    expect(_angle(tester), isNot(0));
    await tester.pumpWidget(_bell(reduce: true));
    expect(_angle(tester), 0);
    expect(await _swings(tester, _cycle), 0);
  });

  testWidgets('locked: no swing; unlocking with a badge swings', (
    tester,
  ) async {
    await tester.pumpWidget(_bell(locked: true));
    expect(await _swings(tester, _cycle), 0);
    await tester.pumpWidget(_bell());
    expect(await _swings(tester, _cycle), 3);
  });

  testWidgets('a resume with a badge swings; going to background stops', (
    tester,
  ) async {
    await tester.pumpWidget(_bell());
    expect(await _swings(tester, _cycle), 3);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(await _swings(tester, const Duration(seconds: 2)), 1);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(_angle(tester), 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    expect(await _swings(tester, _cycle), 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(await _swings(tester, _cycle), 3);
  });

  testWidgets('a rise in the background waits for the resume', (tester) async {
    await tester.pumpWidget(_bell(attention: 1));
    expect(await _swings(tester, _cycle), 3);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpWidget(_bell(attention: 3));
    expect(await _swings(tester, _cycle), 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(await _swings(tester, _cycle), 3);
  });

  testWidgets('a resume while locked waits for the unlock', (tester) async {
    await tester.pumpWidget(_bell(locked: true));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(await _swings(tester, _cycle), 0);
  });
}
