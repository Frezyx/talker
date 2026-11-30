import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/controller/talker_view_controller.dart';
import 'package:talker_flutter/src/ui/widgets/talker_view_appbar.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  test('TalkerScreenTheme accepts material_ui ThemeData', () {
    final materialTheme = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
    );

    final talkerTheme = TalkerScreenTheme.fromTheme(materialTheme);

    expect(talkerTheme.backgroundColor, materialTheme.colorScheme.surface);
    expect(talkerTheme.textColor, materialTheme.colorScheme.onSurface);
  });

  testWidgets('log filter buttons work inside material_ui MaterialApp', (
    tester,
  ) async {
    final talker = Talker(
      filter: TalkerFilter(enabledKeys: [TalkerKey.info]),
    );
    final controller = TalkerViewController(talker: talker);
    addTearDown(controller.dispose);
    final selectedStates = <bool>[];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomScrollView(
            slivers: [
              TalkerViewAppBar(
                title: 'Logs',
                leading: null,
                talker: talker,
                talkerTheme: const TalkerScreenTheme(),
                controller: controller,
                keys: const [TalkerKey.info],
                uniqKeys: const [TalkerKey.info],
                onMonitorTap: () {},
                onSettingsTap: () {},
                onActionsTap: () {},
                onToggleKey: (_, selected) => selectedStates.add(selected),
              ),
              const SliverFillRemaining(child: SizedBox()),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('info'));
    await tester.pump();
    expect(selectedStates, [false]);

    await tester.tap(find.text('info'));
    await tester.pump();
    expect(selectedStates, [false, true]);
  });
}
