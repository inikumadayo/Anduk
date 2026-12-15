import 'package:anduk/core/theme/app_theme.dart';
import 'package:anduk/shared/widgets/cozy_dropdown_field.dart';
import 'package:anduk/shared/widgets/cozy_segmented_pill.dart';
import 'package:anduk/shared/widgets/single_line_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SingleLineBadge dan CozySegmentedPill merender tanpa overflow',
      (tester) async {
    var selected = 'domisili';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                const SingleLineBadge(
                  label: '+ Masuk',
                  tone: BadgeTone.success,
                ),
                CozySegmentedPill<String>(
                  selected: selected,
                  onChanged: (v) => setState(() => selected = v),
                  items: const [
                    CozySegmentItem(value: 'domisili', label: 'Domisili'),
                    CozySegmentItem(value: 'ktp', label: 'KTP'),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    expect(find.text('+ Masuk'), findsOneWidget);
    expect(find.text('Domisili'), findsOneWidget);
    expect(find.text('KTP'), findsOneWidget);

    await tester.tap(find.text('KTP'));
    await tester.pumpAndSettle();
    expect(selected, 'ktp');
  });

  testWidgets('CozyDropdownField membuka CozySheetBody picker dan memilih opsi',
      (tester) async {
    var picked = 'Pekarangan';

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Padding(
              padding: const EdgeInsets.all(16),
              child: CozyDropdownField<String>(
                label: 'Jenis Tanah',
                value: picked,
                options: const [
                  CozyDropdownOption(value: 'Pekarangan', label: 'Pekarangan'),
                  CozyDropdownOption(value: 'Sawah', label: 'Sawah'),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => picked = v);
                },
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Pekarangan'), findsOneWidget);
    await tester.tap(find.text('Pekarangan'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sawah'));
    await tester.pumpAndSettle();

    expect(picked, 'Sawah');
    expect(find.text('Sawah'), findsOneWidget);
  });
}
