import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/features/assets/data/asset_repository.dart';
import 'package:smart_drone_inspection/features/assets/domain/airspace_zones.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/finance_history.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/service_request.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection_chat.dart';

void main() {
  test(
    'evaluateAirspace classifies No-Fly, Restricted, Clear, and null coords',
    () {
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
    },
  );

  test(
    'AssetRepository.listPaged parses pagination metadata cleanly',
    () async {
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
    },
  );

  test(
    'CustomerFinanceHistoryPage.fromJson parses deposits and settlements',
    () {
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
    },
  );

  test(
    'Inspection.isReinspection and InspectionChatThread.unreadCountForUser',
    () {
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
          {
            'id': 'm3',
            'authorUserId': 'inspector-1',
            'readAt': '2026-11-30T08:00:00Z',
          },
        ],
      });
      expect(thread.unreadCountForUser('cust-1'), 1);
    },
  );

  test('AssetRepository.evaluateAirspaceRemote parses BQP matching zones and falls back on errors', () async {
    final dio = Dio(BaseOptions(baseUrl: 'https://api.example.test/api/v1'));
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          expect(options.path, '/airspace/evaluate');
          handler.resolve(
            Response(
              requestOptions: options,
              statusCode: 200,
              data: {
                'latitude': 21.0285,
                'longitude': 105.8542,
                'classification': 'RESTRICTED_ZONE',
                'messageCode': 'MSG28',
                'matchingZones': [
                  {
                    'code': 'BQP-CB-33351',
                    'name': 'Vùng Cấm Bay BQP #33351',
                    'region': 'Việt Nam (cambay.mod.gov.vn)',
                    'zoneType': 'RESTRICTED_ZONE',
                    'latitude': 21.0285,
                    'longitude': 105.8542,
                    'radiusMeters': 900,
                    'distanceMeters': 0,
                    'polygonCoordinates': [
                      {'latitude': 21.02, 'longitude': 105.85},
                      {'latitude': 21.03, 'longitude': 105.85},
                      {'latitude': 21.03, 'longitude': 105.86},
                    ],
                  },
                ],
              },
            ),
          );
        },
      ),
    );
    final res = await AssetRepository(dio)
        .evaluateAirspaceRemote(latitude: 21.0285, longitude: 105.8542);
    expect(res, isNotNull);
    expect(res!.isRestricted, isTrue);
    expect(res.primaryMatch?.zone.code, 'BQP-CB-33351');
    expect(res.primaryMatch?.zone.polygonCoordinates, hasLength(3));

    final failingDio = Dio(
      BaseOptions(baseUrl: 'https://api.example.test/api/v1'),
    );
    failingDio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException(
              requestOptions: options,
              type: DioExceptionType.connectionTimeout,
            ),
          );
        },
      ),
    );
    final fallback = await AssetRepository(failingDio)
        .evaluateAirspaceRemote(latitude: 21.0285, longitude: 105.8542);
    expect(fallback, isNull);
  });

  test('ServiceRequestQuote per-asset breakdowns compute recurring cycle totals and deposit preview', () {
    final req = ServiceRequest.fromJson({
      'id': 'req-multi',
      'ownerCustomerId': 'cust-1',
      'assetId': 'b1',
      'assetIds': ['b1', 'b2', 'b3'],
      'requestAssets': [
        {
          'assetId': 'b1',
          'assetName': 'Tower A',
          'assetCode': 'BLD-A',
          'footprintAreaSquareMeters': 450,
          'structureHeightMeters': 25,
        },
        {
          'assetId': 'b2',
          'assetName': 'Warehouse B',
          'assetCode': 'WH-B',
          'footprintAreaSquareMeters': 900,
          'structureHeightMeters': 14,
        },
        {'assetId': 'b3', 'assetName': 'Annex C', 'assetCode': 'ANX-C'},
      ],
      'description': 'Multi-asset facade & roof sweep',
      'requestedFrom': '2027-03-01',
      'requestedUntil': '2027-05-01',
      'requestType': 'RECURRING',
      'occurrenceCount': 3,
      'status': 'QUOTED',
      'depositRate': 30,
      'createdAt': '2026-12-01T00:00:00Z',
      'currentQuote': {
        'id': 'q-1',
        'scopeSnapshot': '3-building sweep',
        'firstOccurrenceStartAt': '2027-03-01T08:00:00Z',
        'firstOccurrenceEndAt': '2027-03-01T11:00:00Z',
        'pricePerOccurrenceVnd': 2000000,
        'cycleTotalVnd': 6000000,
        'perAssetPricing': true,
        'rowVersion': 1,
        'assetBreakdowns': [
          {
            'assetId': 'b1',
            'assetName': 'Tower A',
            'assetCode': 'BLD-A',
            'itemsSubtotalVnd': 2500000,
            'sharedAllocatedVnd': 250000,
            'totalVnd': 2750000,
            'itemCount': 1,
          },
          {
            'assetId': 'b2',
            'assetName': 'Warehouse B',
            'assetCode': 'WH-B',
            'itemsSubtotalVnd': 2000000,
            'sharedAllocatedVnd': 200000,
            'totalVnd': 2200000,
            'itemCount': 1,
          },
          {
            'assetId': 'b3',
            'assetName': 'Annex C',
            'assetCode': 'ANX-C',
            'itemsSubtotalVnd': 900000,
            'sharedAllocatedVnd': 150000,
            'totalVnd': 1050000,
            'itemCount': 1,
          },
        ],
        'lineItems': [
          {
            'id': 'li-1',
            'assetId': 'b1',
            'itemLabel': 'Roof thermal sweep',
            'unitLabel': 'm²',
            'unitPriceVnd': 5000,
            'quantity': 500,
            'lineTotalVnd': 2500000,
          },
          {
            'id': 'li-s',
            'assetId': null,
            'itemLabel': 'Mobilization fee',
            'unitPriceVnd': 600000,
            'quantity': 1,
            'lineTotalVnd': 600000,
          },
        ],
      },
    });

    expect(req.currentQuote?.perAssetPricing, isTrue);
    expect(req.currentQuote?.assetBreakdowns, hasLength(3));
    expect(
      req.currentQuote?.lineItems.first.formatDisplayLabel(),
      'Roof thermal sweep (500 m²)',
    );
    expect(req.requestAssets.first.footprintAreaSquareMeters, 450);
    expect(req.computeContractTotalVnd(), 18000000);
    expect(req.computeDepositAmount(), 5400000);
  });
}
