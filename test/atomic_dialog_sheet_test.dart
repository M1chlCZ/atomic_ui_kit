import 'package:atomic_ui_kit/atomic_ui_kit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget host(Widget child, {ThemeData? theme}) {
  return MaterialApp(
    theme: theme,
    home: Scaffold(body: Center(child: child)),
  );
}

BoxDecoration cardDecoration(WidgetTester tester) {
  final container = tester.widget<Container>(
    find
        .descendant(
          of: find.byType(NeumorphicCard),
          matching: find.byType(Container),
        )
        .first,
  );
  return container.decoration! as BoxDecoration;
}

Finder dragHandle() {
  return find.byWidgetPredicate((widget) {
    if (widget is! Container) return false;
    final decoration = widget.decoration;
    return decoration is BoxDecoration &&
        decoration.borderRadius == BorderRadius.circular(2);
  });
}

void main() {
  group('AtomicDialog', () {
    testWidgets('renders the title, message, icon, and actions', (tester) async {
      await tester.pumpWidget(
        host(
          AtomicDialog(
            icon: const Icon(Icons.warning_amber),
            title: 'Delete this part?',
            message: 'The preview is rebuilt afterwards.',
            actions: <Widget>[
              AtomicDialogAction(label: 'Cancel'),
              AtomicDialogAction(label: 'Delete', isPrimary: true),
            ],
          ),
        ),
      );

      expect(find.text('Delete this part?'), findsOneWidget);
      expect(find.text('The preview is rebuilt afterwards.'), findsOneWidget);
      expect(find.byIcon(Icons.warning_amber), findsOneWidget);
      expect(find.byType(AtomicDialogAction), findsNWidgets(2));
    });

    testWidgets('requires a title, a message, or content', (tester) async {
      expect(() => AtomicDialog(), throwsAssertionError);
    });

    testWidgets('caps its width at maxWidth', (tester) async {
      await tester.pumpWidget(
        host(const AtomicDialog(title: 'Wide', maxWidth: 300)),
      );
      expect(
        tester.getSize(find.byType(NeumorphicCard)).width,
        lessThanOrEqualTo(300),
      );
    });

    testWidgets('resolves the color and twice the radius from AtomicTheme', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const AtomicDialog(title: 'Themed'),
          theme: ThemeData(
            extensions: const <ThemeExtension<dynamic>>[
              AtomicTheme(baseColor: Color(0xFF123456), radius: 6),
            ],
          ),
        ),
      );

      final decoration = cardDecoration(tester);
      expect(decoration.color, const Color(0xFF123456));
      expect(decoration.borderRadius, BorderRadius.circular(12));
    });

    testWidgets('calls the action callback and pops a result', (tester) async {
      bool? result;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showAtomicDialog<bool>(
                  context: context,
                  child: AtomicDialog(
                    title: 'Confirm',
                    actions: <Widget>[
                      AtomicDialogAction(
                        label: 'OK',
                        isPrimary: true,
                        onPressed: () => Navigator.of(context).pop(true),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm'), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm'), findsNothing);
      expect(result, isTrue);
    });

    testWidgets('dismisses on a barrier tap by default', (tester) async {
      bool? result = true;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showAtomicDialog<bool>(
                  context: context,
                  child: const AtomicDialog(title: 'Dismiss me'),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.text('Dismiss me'), findsNothing);
      expect(result, isNull);
    });

    testWidgets('keeps the dialog on a barrier tap when not dismissible', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showAtomicDialog<void>(
                context: context,
                barrierDismissible: false,
                child: const AtomicDialog(title: 'Stay'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.text('Stay'), findsOneWidget);
    });
  });

  group('AtomicDialogAction', () {
    testWidgets('uses the error color for a destructive action', (tester) async {
      await tester.pumpWidget(
        host(
          AtomicDialog(
            title: 'Delete',
            actions: <Widget>[
              AtomicDialogAction(
                label: 'Delete',
                isDestructive: true,
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      final scheme = Theme.of(tester.element(find.byType(AtomicDialog))).colorScheme;
      final button = tester.widget<TextButton>(find.byType(TextButton));
      expect(button.style!.foregroundColor!.resolve(<WidgetState>{}), scheme.error);
      expect(button.onPressed, isNotNull);
    });
  });

  group('AtomicSheet', () {
    testWidgets('renders the drag handle, title, trailing, and child', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const AtomicSheet(
            title: 'Filters',
            trailing: Icon(Icons.close),
            child: Text('sheet body'),
          ),
        ),
      );

      expect(dragHandle(), findsOneWidget);
      expect(find.text('Filters'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      expect(find.text('sheet body'), findsOneWidget);
    });

    testWidgets('hides the drag handle when asked', (tester) async {
      await tester.pumpWidget(
        host(
          const AtomicSheet(
            showDragHandle: false,
            child: Text('plain'),
          ),
        ),
      );
      expect(dragHandle(), findsNothing);
      expect(find.text('plain'), findsOneWidget);
    });

    testWidgets('resolves the color and top radius from AtomicTheme', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          const AtomicSheet(child: Text('themed')),
          theme: ThemeData(
            extensions: const <ThemeExtension<dynamic>>[
              AtomicTheme(baseColor: Color(0xFF234567), radius: 5),
            ],
          ),
        ),
      );

      final decoration = tester
          .widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(AtomicSheet),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          )
          .decoration as BoxDecoration;
      expect(decoration.color, const Color(0xFF234567));
      expect(
        decoration.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(5)),
      );
    });

    testWidgets('scrolls a long child inside the maximum height', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          AtomicSheet(
            title: 'Long',
            maxHeightFactor: 0.5,
            child: Column(
              children: List<Widget>.generate(
                60,
                (index) => Text('row $index'),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.text('row 0'), findsOneWidget);
    });

    testWidgets('pops a result from showAtomicSheet', (tester) async {
      String? result;
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showAtomicSheet<String>(
                  context: context,
                  child: AtomicSheet(
                    title: 'Pick',
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop('oak'),
                      child: const Text('oak'),
                    ),
                  ),
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('Pick'), findsOneWidget);

      await tester.tap(find.text('oak'));
      await tester.pumpAndSettle();
      expect(find.text('Pick'), findsNothing);
      expect(result, 'oak');
    });

    testWidgets('stays open on a barrier tap when not dismissible', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showAtomicSheet<void>(
                context: context,
                isDismissible: false,
                child: const AtomicSheet(title: 'Sticky'),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(8, 8));
      await tester.pumpAndSettle();
      expect(find.text('Sticky'), findsOneWidget);
    });
  });
}
