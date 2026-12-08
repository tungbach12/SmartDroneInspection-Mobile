import 'package:flutter_test/flutter_test.dart';
import 'package:smart_drone_inspection/features/inspections/domain/inspection_category_helper.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection_evidence.dart';

InspectionEvidence _ev(String id, String? category) {
  return InspectionEvidence(
    id: id,
    inspectionId: 'insp-1',
    fileName: '$id.jpg',
    contentType: 'image/jpeg',
    sizeBytes: 1200,
    createdAt: '2026-10-08T08:00:00Z',
    inspectionItem: category,
  );
}

void main() {
  group('groupByInspectionCategory', () {
    test(
      'orders planned items first, custom alphabetically, uncategorized last',
      () {
        final groups = groupByInspectionCategory<InspectionEvidence>(
          items: <InspectionEvidence>[
            _ev('uncat', null),
            _ev('custom-z', 'West Canopy'),
            _ev('curtain', 'Curtain Wall'),
            _ev('custom-a', 'Access Stair'),
            _ev('roof', 'Roof Deck'),
          ],
          inspectionItems: const <String>['Roof Deck', 'Curtain Wall'],
          categoryOf: (e) => e.inspectionItem,
          uncategorizedLabel: 'Uncategorized / General',
        );

        expect(groups.map((g) => g.label).toList(), <String>[
          'Roof Deck',
          'Curtain Wall',
          'Access Stair',
          'West Canopy',
          'Uncategorized / General',
        ]);
        expect(
          groups.map((g) => g.items.map((e) => e.id).toList()).toList(),
          <List<String>>[
            <String>['roof'],
            <String>['curtain'],
            <String>['custom-a'],
            <String>['custom-z'],
            <String>['uncat'],
          ],
        );
      },
    );
  });
}
