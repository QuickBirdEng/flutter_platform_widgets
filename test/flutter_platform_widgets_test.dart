import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_platform_widgets/flutter_platform_widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final _platforms = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

void main() {
  testWidgets('renders and interacts with platform widgets', (tester) async {
    var switchValue = false;
    var checkboxValue = false;
    var tileTapped = false;
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      PlatformProvider(
        initialPlatform: defaultTargetPlatform,
        builder: (_) => PlatformApp(
          home: StatefulBuilder(
            builder: (context, setState) => PlatformScaffold(
              appBar: PlatformAppBar(title: const Text('Home')),
              body: ListView(
                children: [
                  PlatformTextField(controller: controller, hintText: 'Name'),
                  PlatformSwitch(
                    value: switchValue,
                    onChanged: (value) => setState(() => switchValue = value),
                  ),
                  PlatformCheckbox(
                    value: checkboxValue,
                    onChanged: (value) =>
                        setState(() => checkboxValue = value ?? false),
                  ),
                  PlatformListTile(
                    title: const Text('Tile'),
                    onTap: () => tileTapped = true,
                  ),
                  PlatformTextButton(
                    onPressed: () => showPlatformDialog<void>(
                      context: context,
                      builder: (dialogContext) => PlatformAlertDialog(
                        title: const Text('Dialog'),
                        actions: [
                          PlatformDialogAction(
                            child: const Text('Close'),
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ],
                      ),
                    ),
                    material: (_, _) => MaterialTextButtonData(
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                    ),
                    child: const Text('Open dialog'),
                  ),
                  PlatformElevatedButton(
                    onPressed: () => Navigator.push(
                      context,
                      platformPageRoute(
                        context: context,
                        builder: (_) => PlatformScaffold(
                          appBar: PlatformAppBar(title: const Text('Details')),
                        ),
                      ),
                    ),
                    child: const Text('Open page'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        expect(find.byType(CupertinoApp), findsOneWidget);
        expect(find.byType(CupertinoTextField), findsOneWidget);
        expect(find.byType(CupertinoSwitch), findsOneWidget);
      case TargetPlatform.android:
        expect(find.byType(MaterialApp), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
        expect(find.byType(Switch), findsOneWidget);
        final button = tester.widget<TextButton>(find.byType(TextButton));
        expect(
          button.style?.foregroundColor?.resolve(<WidgetState>{}),
          Colors.red,
        );
      case TargetPlatform.fuchsia:
      case TargetPlatform.linux:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
        fail('Unexpected platform $defaultTargetPlatform');
    }

    await tester.enterText(find.byType(EditableText), 'Ada');
    expect(controller.text, 'Ada');

    await tester.tap(find.byWidgetPredicate((w) => w is PlatformSwitch));
    await tester.pumpAndSettle();
    expect(switchValue, isTrue);

    await tester.tap(find.byWidgetPredicate((w) => w is PlatformCheckbox));
    await tester.pumpAndSettle();
    expect(checkboxValue, isTrue);

    await tester.tap(find.text('Tile'));
    expect(tileTapped, isTrue);

    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    expect(find.text('Dialog'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Dialog'), findsNothing);

    await tester.tap(find.text('Open page'));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is BackButton || w is CupertinoNavigationBarBackButton,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  }, variant: _platforms);
}
