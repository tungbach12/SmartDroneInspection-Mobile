import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_drone_inspection/core/network/api_failure.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';
import 'package:smart_drone_inspection/features/assets/presentation/pages/asset_detail_page.dart';
import 'package:smart_drone_inspection/features/assets/presentation/providers/asset_list_provider.dart';
import 'package:smart_drone_inspection/features/auth/domain/models/auth_session.dart';
import 'package:smart_drone_inspection/features/auth/presentation/forgot_password_page.dart';
import 'package:smart_drone_inspection/features/auth/presentation/login_page.dart';
import 'package:smart_drone_inspection/features/auth/presentation/providers/session_provider.dart';
import 'package:smart_drone_inspection/features/auth/presentation/register_page.dart';
import 'package:smart_drone_inspection/features/auth/domain/models/auth_user.dart';
import 'package:smart_drone_inspection/features/auth/domain/models/user_role.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/finance_history.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/service_request.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/pages/contracts_page.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/pages/create_service_request_page.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/pages/finance_history_page.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/pages/service_request_detail_page.dart';
import 'package:smart_drone_inspection/features/contracts/presentation/providers/contract_providers.dart';
import 'package:smart_drone_inspection/features/dashboard/presentation/customer_dashboard_page.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/knowledge_recommendation.dart';
import 'package:smart_drone_inspection/features/inspections/presentation/inspection_detail_page.dart';
import 'package:smart_drone_inspection/features/inspections/presentation/providers/inspection_detail_provider.dart';
import 'package:smart_drone_inspection/features/inspections/presentation/providers/inspections_provider.dart';
import 'package:smart_drone_inspection/features/inspections/presentation/widgets/sepay_qr_dialog.dart';
import 'package:smart_drone_inspection/features/notifications/domain/models/app_notification.dart';
import 'package:smart_drone_inspection/features/notifications/presentation/providers/notification_providers.dart';
import 'package:smart_drone_inspection/features/profile/presentation/profile_page.dart';
import 'package:smart_drone_inspection/l10n/app_localizations.dart';

class _RejectingNonCustomerAuthNotifier extends AuthNotifier {
  @override
  Future<AuthSession> build() async => const AuthSession.anonymous();

  @override
  Future<ApiResult<AuthSession>> login({
    required String email,
    required String password,
  }) async {
    return const ApiResult.failure(ForbiddenFailure(customerOnlyErrorCode));
  }
}

class _StubAssetsNotifier extends AssetListNotifier {
  _StubAssetsNotifier(this._items);
  final List<Asset> _items;
  @override
  Future<List<Asset>> build() async => _items;
}

class _StubInspectionsNotifier extends InspectionsNotifier {
  _StubInspectionsNotifier(this._items);
  final List<Inspection> _items;
  @override
  Future<List<Inspection>> build() async => _items;
}

class _StubRequestsNotifier extends ServiceRequestsNotifier {
  _StubRequestsNotifier(this._items);
  final List<ServiceRequest> _items;
  @override
  Future<List<ServiceRequest>> build() async => _items;
}

class _StubNotificationsNotifier extends NotificationsNotifier {
  @override
  Future<List<AppNotification>> build() async => const <AppNotification>[];
}

Widget _wrapApp(
  Widget home,
  List<dynamic> overrides, {
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: overrides.cast(),
    child: MaterialApp(
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('vi')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: home,
    ),
  );
}

void main() {
  testWidgets('ContractsPage filters cancelled requests', (tester) async {
    final requests = [
      for (final status in ['ACCEPTED', 'CANCELLED'])
        ServiceRequest.fromJson({
          'id': 'request-$status',
          'description': 'Request $status',
          'requestedFrom': '2026-12-15',
          'status': status,
        }),
    ];

    await tester.pumpWidget(
      _wrapApp(const ContractsPage(), [
        authNotifierProvider.overrideWith(
          _RejectingNonCustomerAuthNotifier.new,
        ),
        assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
        serviceRequestsProvider.overrideWith(
          () => _StubRequestsNotifier(requests),
        ),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Request ACCEPTED'), findsOneWidget);
    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
    expect(chips.map((chip) => (chip.label as Text).data), [
      'All',
      'Open',
      'Quoted',
      'Contract signed',
      'Assigned',
      'Cancelled',
    ]);

    final cancelledFilter = find.widgetWithText(ChoiceChip, 'Cancelled');
    await tester.ensureVisible(cancelledFilter);
    await tester.tap(cancelledFilter);
    await tester.pumpAndSettle();
    expect(find.text('Request CANCELLED'), findsOneWidget);
    expect(find.text('Request ACCEPTED'), findsNothing);
  });

  testWidgets(
    'LoginPage displays Customer-only rejection banner and registration link',
    (tester) async {
      await tester.pumpWidget(
        _wrapApp(const LoginPage(), [
          authNotifierProvider.overrideWith(
            _RejectingNonCustomerAuthNotifier.new,
          ),
        ]),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('go-register-btn')), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('login-email-field')),
        'inspector@sdi.test',
      );
      await tester.enterText(
        find.byKey(const Key('login-password-field')),
        'Password123456789!',
      );
      await tester.tap(find.byKey(const Key('login-submit-btn')));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('exclusively for Customer accounts'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'CustomerDashboardPage shows KPIs, quick actions, and unread bell badge',
    (tester) async {
      tester.view.physicalSize = const Size(430, 932);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      const asset = Asset(
        id: 'a-1',
        name: 'Nhat Tan Bridge',
        code: 'NT-01',
        status: 'ACTIVE',
        categoryId: 'cat-bridge',
        createdAt: '2026-10-01T08:00:00Z',
        locationText: 'Hanoi',
      );
      const insp = Inspection(
        id: 'insp-1',
        assetId: 'a-1',
        assetName: 'Nhat Tan Bridge',
        status: 'COMPLETED',
        plannedStartAt: '2026-10-01T08:00:00Z',
        reportStatus: 'PUBLISHED',
        paymentStatus: 'PAID',
      );

      await tester.pumpWidget(
        _wrapApp(const CustomerDashboardPage(), [
          assetListProvider.overrideWith(
            () => _StubAssetsNotifier(const [asset]),
          ),
          inspectionsNotifierProvider.overrideWith(
            () => _StubInspectionsNotifier(const [insp]),
          ),
          serviceRequestsProvider.overrideWith(
            () => _StubRequestsNotifier(const []),
          ),
          notificationsProvider.overrideWith(_StubNotificationsNotifier.new),
          totalUnreadBadgeProvider.overrideWithValue(3),
        ]),
      );
      await tester.pumpAndSettle();

      expect(find.text('Customer Overview'), findsOneWidget);
      expect(find.text('1 / 1'), findsOneWidget);
      expect(find.text('Nhat Tan Bridge'), findsWidgets);
      expect(find.text('3'), findsOneWidget);
    },
  );

  testWidgets(
    'InspectionDetailPage shows Tracking, Official Report, and Settlement actions',
    (tester) async {
      const version = InspectionReportVersion(
        id: 'ver-1',
        versionNo: 1,
        status: 'PUBLISHED',
        createdAt: '2026-10-02T08:00:00Z',
        publishedAt: '2026-10-03T08:00:00Z',
        droneSummary: 'DJI · Matrice 350 RTK · SN-001',
        flightPermitFileName: 'permit-2026.pdf',
      );
      const bundle = CustomerInspectionBundle(
        inspection: Inspection(
          id: 'insp-1',
          assetId: 'a-1',
          assetName: 'Nhat Tan Bridge',
          status: 'COMPLETED',
          inspectorName: 'Pham Van Bay',
          managerName: 'Tran Minh Quan Ly',
          droneModel: 'Matrice 350 RTK',
          droneSerialNumber: 'SN-001',
          flightPermitFileName: 'permit-2026.pdf',
          reportStatus: 'PUBLISHED',
          reportVersionNo: 1,
          reportAccepted: false,
          paymentStatus: 'PAYMENT_DUE',
          clarificationCount: 0,
        ),
        findings: [
          InspectionFinding(
            id: 'f-1',
            inspectionId: 'insp-1',
            status: 'CONFIRMED',
            findingCode: 'F-1',
            defectLabel: 'Bolt oxidation',
            severity: 'HIGH',
            technicalNotes: 'Light surface oxidation on span 2 bolts.',
          ),
        ],
        reportVersions: [version],
        paymentStatus: ReportPaymentStatus(
          reportAccepted: false,
          paid: false,
          paymentStatus: 'PAYMENT_DUE',
          amount: 11000000,
        ),
      );
      const aiSummary = ReportAiSummary(
        summary: 'Deck surface shows light oxidation in Zone 2.',
        keyHighlights: ['Zone 2 fastener rust'],
        recommendedActions: 'Coat affected bolts during scheduled window.',
        overallRisk: 'LOW',
      );

      await tester.pumpWidget(
        _wrapApp(const InspectionDetailPage(inspectionId: 'insp-1'), [
          inspectionBundleProvider('insp-1')
              .overrideWith((ref) async => bundle),
          reportAiSummaryProvider((inspectionId: 'insp-1', versionId: 'ver-1'))
              .overrideWith((ref) async => aiSummary),
        ]),
      );
      await tester.pumpAndSettle();

      expect(find.text('Inspector: Pham Van Bay'), findsOneWidget);
      expect(find.text('Manager: Tran Minh Quan Ly'), findsOneWidget);
      expect(find.textContaining('SN-001'), findsNothing);
      await tester.scrollUntilVisible(
        find.text('F-1 · Bolt oxidation'),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView).first,
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.text('F-1 · Bolt oxidation'), findsOneWidget);
      expect(
        find.text(
          'Note: Light surface oxidation on span 2 bolts.',
          findRichText: true,
        ),
        findsOneWidget,
      );

      // Switch to Report tab.
      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('download-official-pdf-btn')),
        findsOneWidget,
      );
      expect(find.textContaining('Zone 2 fastener rust'), findsOneWidget);

      // Switch to Settlement tab.
      await tester.tap(find.text('Settlement'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('settlement-download-pdf-btn')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('accept-report-btn')), findsOneWidget);
      expect(
        find.byKey(const Key('request-clarification-btn')),
        findsOneWidget,
      );
      expect(find.text('11,000,000 ₫'), findsOneWidget);
    },
  );

  testWidgets(
    'Settlement shows the localized amount due from the API after a 25% deposit',
    (tester) async {
      final bundle = CustomerInspectionBundle(
        inspection: const Inspection(
          id: 'insp-1',
          assetId: 'a-1',
          assetName: 'Nhat Tan Bridge',
          status: 'COMPLETED',
          reportStatus: 'PUBLISHED',
        ),
        findings: const [],
        reportVersions: const [
          InspectionReportVersion(
            id: 'ver-1',
            versionNo: 1,
            status: 'PUBLISHED',
            createdAt: '2026-10-02T08:00:00Z',
          ),
        ],
        paymentStatus: ReportPaymentStatus.fromJson({
          'reportAccepted': true,
          'paid': false,
          'paymentStatus': 'PAYMENT_DUE',
          'amount': 8000000,
          'depositRate': 25,
          'depositAmount': 2000000,
          'balanceAmount': 6000000,
          'depositStatus': 'PAID',
          'paymentDueAt': '2099-12-26T12:00:00Z',
        }),
      );

      await tester.pumpWidget(
        _wrapApp(const InspectionDetailPage(inspectionId: 'insp-1'), [
          inspectionBundleProvider('insp-1')
              .overrideWith((ref) async => bundle),
        ], locale: const Locale('vi')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(Tab, 'Thanh toán'));
      await tester.pumpAndSettle();

      expect(find.text('Số tiền cần thanh toán'), findsOneWidget);
      expect(find.text('Đến hạn 26/12/2099'), findsOneWidget);
      expect(find.textContaining('Net 15'), findsNothing);
      expect(find.textContaining('70%'), findsNothing);
      expect(find.text('8,000,000 ₫'), findsOneWidget);
      expect(find.text('-2,000,000 ₫'), findsOneWidget);
      expect(find.text('6,000,000 ₫'), findsOneWidget);
    },
  );

  testWidgets('Paid invoice separates settlement from the total paid', (
    tester,
  ) async {
    final bundle = CustomerInspectionBundle(
      inspection: const Inspection(
        id: 'insp-1',
        assetId: 'a-1',
        status: 'COMPLETED',
        reportStatus: 'PUBLISHED',
      ),
      findings: const [],
      reportVersions: const [
        InspectionReportVersion(
          id: 'ver-1',
          versionNo: 1,
          status: 'PUBLISHED',
          createdAt: '2026-10-02T08:00:00Z',
        ),
      ],
      paymentStatus: const ReportPaymentStatus(
        reportAccepted: true,
        paid: true,
        paymentStatus: 'PAID',
        amount: 11000000,
        depositRate: 30,
        depositAmount: 3300000,
        balanceAmount: 7700000,
        depositStatus: 'PAID',
      ),
    );

    await tester.pumpWidget(
      _wrapApp(
        const InspectionDetailPage(inspectionId: 'insp-1', initialTab: 2),
        [
          inspectionBundleProvider('insp-1')
              .overrideWith((ref) async => bundle),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Balance paid after deposit'), findsOneWidget);
    expect(find.text('7,700,000 ₫'), findsOneWidget);
    expect(find.text('Total paid'), findsOneWidget);
    expect(find.text('11,000,000 ₫'), findsWidgets);
  });

  testWidgets(
    'RegisterPage and ForgotPasswordPage show step progress and password bar',
    (tester) async {
      await tester.pumpWidget(_wrapApp(const RegisterPage(), const []));
      await tester.pumpAndSettle();

      expect(find.text('Account details'), findsOneWidget);
      expect(find.text('Verification'), findsOneWidget);
      expect(find.text('0/15+ characters'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('register-password-field')),
        'StrongPass123456!',
      );
      await tester.pumpAndSettle();
      expect(find.text('17/15+ characters'), findsOneWidget);

      await tester.pumpWidget(_wrapApp(const ForgotPasswordPage(), const []));
      await tester.pumpAndSettle();
      expect(find.text('Verify email'), findsOneWidget);
      expect(find.text('Reset password'), findsWidgets);
    },
  );

  testWidgets(
    'SepayQrDialog shows bank details, SDI transfer content, and settles when check succeeds',
    (tester) async {
      var settled = false;
      const details = SepayCheckoutDetails(
        orderCode: 987654321,
        amount: 5000000,
        paymentLinkId: '987654321',
        checkoutUrl: 'https://vietqr.app/img?acc=07723264801&bank=TPB&amount=5000000&des=SDI987654321&holder=TEST%20HOLDER',
        qrCode: 'SDI987654321',
      );

      await tester.pumpWidget(
        _wrapApp(
          SepayQrDialog(
            details: details,
            checkPaymentStatus: () async => const ApiResult.success(
              ReportPaymentStatus(
                reportAccepted: true,
                paid: true,
                paymentStatus: 'PAID',
              ),
            ),
            onSettled: () => settled = true,
          ),
          const [],
        ),
      );
      await tester.pump();

      expect(find.text('Sepay VietQR'), findsOneWidget);
      expect(find.text('TPB'), findsOneWidget);
      expect(find.text('07723264801'), findsOneWidget);
      expect(find.text('SDI987654321'), findsOneWidget);

      await tester.tap(find.byKey(const Key('sepay-check-status-btn')));
      await tester.pumpAndSettle();

      expect(settled, isTrue);
    },
  );

  testWidgets('Quote shows available minimums and hides absent legacy fields', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final request = ServiceRequest.fromJson({
      'id': 'quote-with-legacy-item',
      'assetId': 'asset-1',
      'description': 'Bridge inspection',
      'status': 'QUOTED',
      'currentQuote': {
        'id': 'quote-1',
        'pricePerOccurrenceVnd': 1200000,
        'lineItems': [
          {
            'itemLabel': 'Bridge piers',
            'unitPriceVnd': 1000000,
            'minPhotos': 4,
          },
          {'itemLabel': 'Approach road', 'unitPriceVnd': 200000},
        ],
      },
    });

    await tester.pumpWidget(
      _wrapApp(ServiceRequestDetailPage(requestId: request.id), [
        assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
        contractDepositRateProvider.overrideWith((ref) async => 30),
        serviceRequestDetailProvider(request.id)
            .overrideWith((ref) async => request),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bridge piers'), findsOneWidget);
    expect(find.text('Minimum photos 4 · Minimum videos 0'), findsOneWidget);
    expect(find.text('Approach road'), findsOneWidget);
    expect(find.textContaining('Minimum photos'), findsOneWidget);
  });

  testWidgets('Quote shows independent minimums under each building', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final request = ServiceRequest.fromJson({
      'id': 'quote-with-two-buildings',
      'assetId': 'asset-1',
      'description': 'Two-building inspection',
      'status': 'QUOTED',
      'requestAssets': [
        {'assetId': 'asset-1', 'assetName': 'Công trình A'},
        {'assetId': 'asset-2', 'assetName': 'Công trình B'},
      ],
      'currentQuote': {
        'id': 'quote-2',
        'pricePerOccurrenceVnd': 2000000,
        'perAssetPricing': true,
        'assetBreakdowns': [
          {
            'assetId': 'asset-1',
            'assetName': 'Công trình A',
            'totalVnd': 1000000,
            'itemCount': 1,
          },
          {
            'assetId': 'asset-2',
            'assetName': 'Công trình B',
            'totalVnd': 1000000,
            'itemCount': 1,
          },
        ],
        'lineItems': [
          {
            'assetId': 'asset-1',
            'itemLabel': 'Mặt ngoài',
            'unitPriceVnd': 1000000,
            'minPhotos': 4,
            'minVideos': 1,
          },
          {
            'assetId': 'asset-2',
            'itemLabel': 'Mặt ngoài',
            'unitPriceVnd': 1000000,
            'minPhotos': 6,
            'minVideos': 2,
          },
        ],
      },
    });

    await tester.pumpWidget(
      _wrapApp(ServiceRequestDetailPage(requestId: request.id), [
        assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
        contractDepositRateProvider.overrideWith((ref) async => 30),
        serviceRequestDetailProvider(request.id)
            .overrideWith((ref) async => request),
      ], locale: const Locale('vi')),
    );
    await tester.pumpAndSettle();

    Finder building(String name) => find.ancestor(
      of: find.text(name),
      matching: find.byType(ExpansionTile),
    );
    for (final name in ['Công trình A', 'Công trình B']) {
      await tester.ensureVisible(building(name));
      await tester.tap(building(name));
      await tester.pumpAndSettle();
    }

    expect(
      find.descendant(
        of: building('Công trình A'),
        matching: find.text('Ảnh tối thiểu 4 · Video tối thiểu 1'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: building('Công trình B'),
        matching: find.text('Ảnh tối thiểu 6 · Video tối thiểu 2'),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'ServiceRequestDetailPage shows contract deposit QR/VNPay when pending',
    (tester) async {
      final pendingReq = ServiceRequest.fromJson({
        'id': 'req-dep-1',
        'ownerCustomerId': 'cust-1',
        'assetId': 'asset-1',
        'description': 'Bridge thermal inspection',
        'requestedFrom': '2026-11-25T08:00:00Z',
        'requestedUntil': '2026-11-25T17:00:00Z',
        'timezone': 'Asia/Ho_Chi_Minh',
        'windowStart': '08:00',
        'windowEnd': '17:00',
        'requestType': 'RECURRING',
        'occurrenceCount': 3,
        'status': 'CONTRACT_SIGNED',
        'contractFileName': 'signed-contract.pdf',
        'contractSizeBytes': 102400,
        'createdAt': '2026-10-20T08:00:00Z',
        'depositRate': 30,
        'depositStatus': 'PENDING',
        'depositAmount': 9000000,
      });

      await tester.pumpWidget(
        _wrapApp(const ServiceRequestDetailPage(requestId: 'req-dep-1'), [
          assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
          contractDepositRateProvider.overrideWith((ref) async => 30.0),
          serviceRequestDetailProvider('req-dep-1')
              .overrideWith((ref) async => pendingReq),
        ]),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('deposit-pay-sepay-btn')),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.byKey(const Key('deposit-pay-sepay-btn')), findsOneWidget);
      expect(find.byKey(const Key('deposit-pay-vnpay-btn')), findsOneWidget);
      expect(find.text('9,000,000 ₫'), findsOneWidget);
    },
  );

  testWidgets(
    'ServiceRequestDetailPage requires online Sepay or VNPay deposit when deposit is PENDING',
    (tester) async {
      final pendingDepositReq = ServiceRequest.fromJson({
        'id': 'req-dep-2',
        'ownerCustomerId': 'cust-1',
        'assetId': 'asset-1',
        'description': 'Bridge thermal inspection',
        'requestedFrom': '2026-11-25T08:00:00Z',
        'requestedUntil': '2026-11-25T17:00:00Z',
        'timezone': 'Asia/Ho_Chi_Minh',
        'windowStart': '08:00',
        'windowEnd': '17:00',
        'requestType': 'ONE_TIME',
        'status': 'CONTRACT_SIGNED',
        'contractFileName': 'signed-contract.pdf',
        'contractSizeBytes': 102400,
        'createdAt': '2026-10-20T08:00:00Z',
        'depositRate': 25,
        'depositStatus': 'PENDING',
        'depositAmount': 2500000,
      });

      expect(pendingDepositReq.isDepositClearedForDispatch, isFalse);

      await tester.pumpWidget(
        _wrapApp(const ServiceRequestDetailPage(requestId: 'req-dep-2'), [
          assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
          contractDepositRateProvider.overrideWith((ref) async => 25.0),
          serviceRequestDetailProvider('req-dep-2')
              .overrideWith((ref) async => pendingDepositReq),
        ]),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('deposit-pay-vnpay-btn')),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(find.byKey(const Key('deposit-pay-sepay-btn')), findsOneWidget);
      expect(find.byKey(const Key('deposit-pay-vnpay-btn')), findsOneWidget);
    },
  );

  testWidgets(
    'ServiceRequestDetailPage unlocks guidance and exposes deposit receipt proof when online deposit is PAID',
    (tester) async {
      final paidOnlineReq = ServiceRequest.fromJson({
        'id': 'req-dep-3',
        'ownerCustomerId': 'cust-1',
        'assetId': 'asset-1',
        'description': 'Solar panel inspection',
        'requestedFrom': '2026-11-25T08:00:00Z',
        'requestedUntil': '2026-11-25T17:00:00Z',
        'timezone': 'Asia/Ho_Chi_Minh',
        'windowStart': '08:00',
        'windowEnd': '17:00',
        'requestType': 'ONE_TIME',
        'status': 'CONTRACT_SIGNED',
        'contractFileName': 'signed-contract.pdf',
        'contractSizeBytes': 102400,
        'createdAt': '2026-10-20T08:00:00Z',
        'depositRate': 30,
        'depositStatus': 'PAID',
        'depositAmount': 3000000,
        'depositMethod': 'SEPAY',
        'depositReference': 'SP-2026-10',
        'depositReceiptFileName': 'contract-deposit-receipt-req-dep-.pdf',
        'occurrences': [
          {
            'id': 'occ-1',
            'occurrenceIndex': 1,
            'plannedStartAt': '2026-12-01T01:00:00Z',
            'plannedEndAt': '2026-12-01T03:00:00Z',
            'status': 'PENDING_ASSIGNMENT',
            'totalPrice': 10000000,
          },
        ],
      });

      expect(paidOnlineReq.isDepositClearedForDispatch, isTrue);

      await tester.pumpWidget(
        _wrapApp(const ServiceRequestDetailPage(requestId: 'req-dep-3'), [
          assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
          contractDepositRateProvider.overrideWith((ref) async => 30.0),
          serviceRequestDetailProvider('req-dep-3')
              .overrideWith((ref) async => paidOnlineReq),
        ]),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.byKey(const Key('download-deposit-receipt-btn')),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.byKey(const Key('download-deposit-receipt-btn')),
        findsOneWidget,
      );
      expect(find.textContaining('SP-2026-10'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.textContaining('No action is required right now'),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.textContaining('No action is required right now'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'ServiceRequestDetailPage suppresses Open inspection for CANCELLED occurrence and shows all-cancelled guidance',
    (tester) async {
      final cancelledReq = ServiceRequest.fromJson({
        'id': 'req-can-1',
        'ownerCustomerId': 'cust-1',
        'assetId': 'asset-1',
        'description': 'Annual facade flight',
        'requestedFrom': '2026-12-01',
        'requestedUntil': '2026-12-01',
        'timezone': 'Asia/Ho_Chi_Minh',
        'windowStart': '08:00',
        'windowEnd': '17:00',
        'requestType': 'ONE_TIME',
        'status': 'CONTRACT_SIGNED',
        'createdAt': '2026-10-20T08:00:00Z',
        'occurrences': [
          {
            'id': 'occ-can',
            'occurrenceIndex': 1,
            'plannedStartAt': '2026-12-01T01:00:00Z',
            'plannedEndAt': '2026-12-01T03:00:00Z',
            'status': 'CANCELLED',
            'inspectionId': 'insp-orphan',
            'totalPrice': 5000000,
          },
        ],
      });

      await tester.pumpWidget(
        _wrapApp(const ServiceRequestDetailPage(requestId: 'req-can-1'), [
          assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
          contractDepositRateProvider.overrideWith((ref) async => 30.0),
          serviceRequestDetailProvider('req-can-1')
              .overrideWith((ref) async => cancelledReq),
        ]),
      );
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.textContaining(
          'All inspection flights in this request have been cancelled',
        ),
        200,
        scrollable: find.descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.byKey(const Key('open-occurrence-inspection-occ-can')),
        findsNothing,
      );
    },
  );

  testWidgets(
    'CreateServiceRequestPage locks re-inspection mode and blocks assets with active requests',
    (tester) async {
      final asset = Asset.fromJson({
        'id': 'a-active',
        'code': 'TWR-01',
        'name': 'Active Tower',
        'locationText': 'District 1',
        'status': 'ACTIVE',
        'categoryId': 'c-1',
        'createdAt': '2026-10-01T00:00:00Z',
      });
      final activeReq = ServiceRequest.fromJson({
        'id': 'r-open',
        'ownerCustomerId': 'cust-1',
        'assetId': 'a-active',
        'description': 'Existing active request',
        'requestedFrom': '2026-12-15',
        'requestedUntil': '2026-12-15',
        'timezone': 'Asia/Ho_Chi_Minh',
        'windowStart': '08:00',
        'windowEnd': '17:00',
        'requestType': 'ONE_TIME',
        'status': 'OPEN',
        'createdAt': '2026-10-20T08:00:00Z',
      });

      await tester.pumpWidget(
        _wrapApp(const CreateServiceRequestPage(), [
          assetListProvider.overrideWith(() => _StubAssetsNotifier([asset])),
          serviceRequestsProvider.overrideWith(
            () => _StubRequestsNotifier([activeReq]),
          ),
          serviceRequestLeadDaysProvider.overrideWith((ref) async => 15),
        ]),
      );
      await tester.pumpAndSettle();

      expect(
        find.textContaining('already has an active service request'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _wrapApp(
          const CreateServiceRequestPage(
            sourceInspectionId: 'insp-1',
            initialAssetId: 'a-active',
          ),
          [
            assetListProvider.overrideWith(() => _StubAssetsNotifier([asset])),
            serviceRequestsProvider.overrideWith(
              () => _StubRequestsNotifier([activeReq]),
            ),
            serviceRequestLeadDaysProvider.overrideWith((ref) async => 15),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('reinspection-request-banner')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'InspectionDetailPage renders CANCELLED banner, droneSummary, and gates Re-inspection',
    (tester) async {
      final bundle = CustomerInspectionBundle(
        inspection: Inspection.fromJson({
          'id': 'insp-reinsp',
          'assetId': 'a-1',
          'assetName': 'Saigon Tower',
          'status': 'CANCELLED',
          'inspectionType': 'RE_INSPECTION',
          'paymentStatus': 'PAID',
          'paymentAmount': 6000000,
          'reportStatus': 'PUBLISHED',
          'reportAccepted': true,
        }),
        findings: [
          InspectionFinding.fromJson({
            'id': 'f-del',
            'inspectionId': 'insp-reinsp',
            'status': 'CONFIRMED',
            'findingCode': 'DEL-1',
            'defectLabel': 'Soft deleted crack',
            'severity': 'LOW',
            'technicalNotes': '',
            'isDeleted': true,
          }),
        ],
        reportVersions: [
          InspectionReportVersion.fromJson({
            'id': 'ver-1',
            'versionNo': 1,
            'status': 'PUBLISHED',
            'createdAt': '2026-11-30T08:00:00Z',
            'summary': 'Verified repair',
            'reportContext': {
              'assignedDrone': {
                'manufacturer': 'DJI',
                'model': 'M300 RTK',
                'serialNumber': 'SN-999',
              },
            },
          }),
        ],
        paymentStatus: ReportPaymentStatus.fromJson({
          'paid': true,
          'reportAccepted': true,
          'paymentStatus': 'PAID',
          'amount': 6000000,
        }),
      );

      await tester.pumpWidget(
        _wrapApp(
          const InspectionDetailPage(
            inspectionId: 'insp-reinsp',
            initialTab: 0,
          ),
          [
            inspectionBundleProvider('insp-reinsp')
                .overrideWith((ref) async => bundle),
            reportAiSummaryProvider((
              inspectionId: 'insp-reinsp',
              versionId: 'ver-1',
            )).overrideWith((ref) async => null),
            knowledgeRecommendationsProvider('insp-reinsp').overrideWith(
              (ref) async => const KnowledgeRecommendationResponse(),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('inspection-halted-banner')), findsOneWidget);
      expect(find.textContaining('Soft deleted crack'), findsNothing);

      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('reinspection-deliverable-banner')),
        findsOneWidget,
      );
      expect(find.textContaining('DJI · M300 RTK · SN-999'), findsOneWidget);

      await tester.tap(find.text('Settlement'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('request-reinspection-btn')), findsNothing);
    },
  );

  testWidgets(
    'FinanceHistoryPage displays Contract deposits and Flight settlements',
    (tester) async {
      final pageData = CustomerFinanceHistoryPage.fromJson({
        'page': 0,
        'size': 20,
        'totalElements': 1,
        'contractDeposits': [
          {
            'requestId': 'req-1',
            'assetName': 'Vietcombank Tower',
            'currency': 'VND',
            'depositRate': 30,
            'amount': 3300000,
            'depositMethod': 'SEPAY',
            'reference': 'DEP-VND-1',
          },
        ],
        'content': [
          {
            'occurrenceId': 'occ-1',
            'requestId': 'req-1',
            'occurrenceIndex': 1,
            'assetName': 'Vietcombank Tower',
            'currency': 'VND',
            'amount': 7700000,
            'status': 'PAID',
            'paymentMethod': 'VNPAY',
            'reference': 'VNP-88',
          },
        ],
      });

      await tester.pumpWidget(
        _wrapApp(const FinanceHistoryPage(), [
          customerFinanceHistoryProvider(0)
              .overrideWith((ref) async => pageData),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Vietcombank Tower'), findsWidgets);
      expect(find.textContaining('DEP-VND-1'), findsOneWidget);
    },
  );

  testWidgets(
    'ProfilePage renders Edit profile button and Finance History link',
    (tester) async {
      final authSession = AuthSession.authenticated(
        const AuthUser(
          id: 'u-1',
          email: 'cust@sdi.test',
          fullName: 'Saigon Infra',
          roles: [UserRole.customer],
        ),
      );
      await tester.pumpWidget(
        _wrapApp(const ProfilePage(), [
          authNotifierProvider.overrideWith(
            () => _AuthenticatedAuthNotifier(authSession),
          ),
        ]),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('edit-profile-btn')), findsOneWidget);
      expect(
        find.byKey(const Key('profile-finance-history-tile')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'AssetDetailPage wraps long airspace alert without overflow and exposes clean specs/actions',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      const asset = Asset(
        id: 'asset-nfz-1',
        code: 'LA-BRIDGE-04',
        name: 'Cầu Vượt Cảng Quốc tế Long An',
        locationText: 'Tỉnh lộ 830, Cần Giuộc, Long An',
        latitude: 10.8188,
        longitude: 106.6519,
        status: 'ACTIVE',
        categoryId: 'cat-1',
        createdAt: '2026-11-01T00:00:00Z',
        structureHeightMeters: 38,
        footprintAreaSquareMeters: 11200,
        description: 'Cầu dẫn bê tông dự ứng lực.',
        inspectionItems: ['Mố cầu', 'Dầm chính'],
      );

      await tester.pumpWidget(
        _wrapApp(const AssetDetailPage(assetId: 'asset-nfz-1'), [
          assetDetailProvider('asset-nfz-1').overrideWith((ref) async => asset),
          assetDocumentsProvider('asset-nfz-1')
              .overrideWith((ref) async => const <AssetDocument>[]),
          assetCategoriesProvider.overrideWith(
            (ref) async => const [
              AssetCategory(id: 'cat-1', code: 'BRIDGE', name: 'Bridge'),
            ],
          ),
        ]),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Asset Detail'), findsOneWidget);
      expect(find.text('38 m'), findsOneWidget);
      expect(find.text('11,200 m²'), findsOneWidget);
      expect(find.text('Bridge'), findsOneWidget);
      expect(find.text('Mố cầu'), findsOneWidget);
      expect(find.byKey(const Key('asset-edit-btn')), findsOneWidget);
      expect(find.byKey(const Key('asset-more-menu-btn')), findsOneWidget);
    },
  );

  testWidgets(
    'ServiceRequestDetailPage hides zero media minimums and shows chat action in AppBar',
    (tester) async {
      final request = ServiceRequest.fromJson({
        'id': 'req-zero-mins',
        'assetId': 'asset-1',
        'description': 'Tower inspection',
        'requestedFrom': '2026-12-31',
        'windowStart': '08:00:00',
        'windowEnd': '17:00:00',
        'status': 'QUOTED',
        'currentQuote': {
          'id': 'quote-1',
          'pricePerOccurrenceVnd': 2500000,
          'lineItems': [
            {
              'itemLabel': 'Concrete foundation',
              'unitPriceVnd': 2500000,
              'minPhotos': 0,
              'minVideos': 0,
            },
          ],
        },
      });

      await tester.pumpWidget(
        _wrapApp(ServiceRequestDetailPage(requestId: request.id), [
          assetListProvider.overrideWith(() => _StubAssetsNotifier(const [])),
          contractDepositRateProvider.overrideWith((ref) async => 30),
          serviceRequestDetailProvider(request.id)
              .overrideWith((ref) async => request),
        ]),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('service-request-chat-btn')), findsOneWidget);
      expect(find.text('Concrete foundation'), findsOneWidget);
      expect(find.textContaining('Minimum photos 0'), findsNothing);
      expect(find.textContaining('08:00–17:00'), findsOneWidget);
    },
  );
}

class _AuthenticatedAuthNotifier extends AuthNotifier {
  _AuthenticatedAuthNotifier(this._session);
  final AuthSession _session;
  @override
  Future<AuthSession> build() async => _session;
}
