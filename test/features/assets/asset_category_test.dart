import 'package:flutter_test/flutter_test.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';

void main() {
  test('parses bilingual EN/VI fields and resolves active locale', () {
    final category = AssetCategory.fromJson({
      'id': 'cat-1',
      'code': 'HIGH_RISE_OFFICE',
      'name': 'High-Rise Office & Curtain Wall',
      'nameVi': 'Tòa tháp Văn phòng & Kính mặt dựng',
      'description': 'Office towers and curtain walls',
      'descriptionVi': 'Cao ốc văn phòng và vách kính',
      'active': true,
    });

    expect(category.nameVi, 'Tòa tháp Văn phòng & Kính mặt dựng');
    expect(category.localizedName('en'), 'High-Rise Office & Curtain Wall');
    expect(category.localizedName('vi'), 'Tòa tháp Văn phòng & Kính mặt dựng');
    expect(
      category.localizedDescription('en'),
      'Office towers and curtain walls',
    );
    expect(
      category.localizedDescription('vi'),
      'Cao ốc văn phòng và vách kính',
    );
  });

  test(
    'falls back to primary English fields when Vietnamese copy is missing',
    () {
      final category = AssetCategory.fromJson({
        'id': 'cat-2',
        'code': 'WAREHOUSE',
        'name': 'Logistics Warehouse',
        'nameVi': '   ',
        'description': 'Distribution hubs',
        'descriptionVi': null,
        'active': true,
      });

      expect(category.localizedName('vi'), 'Logistics Warehouse');
      expect(category.localizedDescription('vi'), 'Distribution hubs');
    },
  );
}
