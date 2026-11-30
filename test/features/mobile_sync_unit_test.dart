import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/features/assets/data/asset_repository.dart';
import 'package:smart_drone_inspection/features/assets/domain/airspace_zones.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/finance_history.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection_chat.dart';

void main() {
  test('evaluateAirspace classifies No-Fly, Restricted, Clear, and null coords', () {
    expect(evaluateAirspace(null, 106.6), isNull);

    final noFly = evaluateAirspace(10.8188, 106.6519)!;
    expect(noFly.isNoFly, isTrue);
    expect(noFly.primaryMatch?.zone.code, 'VN-NFZ-SGN-TSN-CORE');

    final restricted = evaluateAirspace(10.7789, 106.7082)!;
    expect(restricted.isRestricted, isTrue);
    expect(restricted.isNoFly, isFalse);

    final clear = evaluateAirspace(10.50, 106.20)!;
    expect(clear.classification, AirspaceClassification.clearZone);
    expect(clear.matchingZones, isEmpty);
  });

  test('AssetRepository.listPaged parses pagination metadata cleanly', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'page': 1,
                'totalPages': 3,
                'total': 45,
                'items': [
                  {
                    'id': 'a-1',
                    'code': 'BLD-01',
                    'name': 'Saigon Tower',
                    'locationText': 'District 1',
                    'status': 'ACTIVE',
                    'categoryId': 'cat-1',
                    'createdAt': '2026-10-01T00:00:00Z',
                  },
                ],
              },
            ),
          );
        },
      ),
    );
    final res = await AssetRepository(dio).listPaged(page: 1, pageSize: 20);
    final page = (res as ApiSuccess<AssetPageResult>).data;
    expect(page.page, 1);
    expect(page.totalPages, 3);
    expect(page.total, 45);
    expect(page.hasMore, isTrue);
    expect(page.items.single.name, 'Saigon Tower');
  });

  test('CustomerFinanceHistoryPage.fromJson parses deposits and settlements', () {
    final page = CustomerFinanceHistoryPage.fromJson({
      'page': 0,
      'size': 20,
      'totalElements': 1,
      'contractDeposits': [
        {
          'requestId': 'req-1',
          'assetName': 'Landmark Annex',
          'currency': 'VND',
          'depositRate': 30,
          'amount': 3300000,
          'depositMethod': 'SEPAY',
          'reference': 'DEP-001',
          'confirmedAt': '2026-11-29T09:00:00Z',
        },
      ],
      'content': [
        {
          'occurrenceId': 'occ-1',
          'requestId': 'req-1',
          'occurrenceIndex': 1,
          'assetName': 'Landmark Annex',
          'currency': 'VND',
          'amount': 7700000,
          'status': 'PAID',
          'paymentMethod': 'VNPAY',
          'reference': 'VNP-777',
          'confirmedAt': '2026-11-30T10:00:00Z',
        },
      ],
    });
    expect(page.contractDeposits, hasLength(1));
    expect(page.contractDeposits.single.amount, 3300000);
    expect(page.content.single.status, 'PAID');
    expect(page.content.single.paymentMethod, 'VNPAY');
  });

  test('Inspection.isReinspection and InspectionChatThread.unreadCountForUser', () {
    final reinsp = Inspection.fromJson({
      'id': 'insp-r',
      'assetId': 'a-1',
      'status': 'COMPLETED',
      'inspectionType': 'RE_INSPECTION',
    });
    expect(reinsp.isReinspection, isTrue);

    final thread = InspectionChatThread.fromJson({
      'inspectionId': 'insp-1',
      'messages': [
        {'id': 'm1', 'authorUserId': 'inspector-1', 'readAt': null},
        {'id': 'm2', 'authorUserId': 'cust-1', 'readAt': null},
        {'id': 'm3', 'authorUserId': 'inspector-1', 'readAt': '2026-11-30T08:00:00Z'},
      ],
    });
    expect(thread.unreadCountForUser('cust-1'), 1);
  });
}
