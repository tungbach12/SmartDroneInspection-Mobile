import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/network/api_failure.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/core/network/providers.dart';
import 'package:smart_drone_inspection/core/utils/formatters.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/finance_history.dart';
import 'package:smart_drone_inspection/features/contracts/domain/models/service_request.dart';
import 'package:smart_drone_inspection/features/inspections/domain/models/inspection.dart';

class ContractRepository {
  ContractRepository(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> refundReview(
    String requestId,
    String occurrenceId,
  ) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/contracts/requests/$requestId/occurrences/$occurrenceId/refunds',
    );
    return response.data!;
  }

  Future<Map<String, dynamic>> financeTimeline(String occurrenceId) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/contracts/finance-timeline/$occurrenceId',
    );
    return response.data!;
  }

  Future<Uint8List> refundReceipt(String occurrenceId, String refundId) async {
    final response = await _dio.get<List<int>>(
      '/contracts/finance-timeline/$occurrenceId/refunds/$refundId/receipt',
      options: Options(responseType: ResponseType.bytes),
    );
    if (response.headers.value('content-type')?.split(';').first !=
        'application/pdf') {
      throw const FormatException();
    }
    return Uint8List.fromList(response.data!);
  }

  Future<(Uint8List, String)> transferReceipt(
    String occurrenceId,
    String proofId,
  ) async {
    final response = await _dio.get<List<int>>(
      '/contracts/finance-timeline/$occurrenceId/proofs/$proofId',
      options: Options(responseType: ResponseType.bytes),
    );
    final type = response.headers.value('content-type')?.split(';').first;
    final ext = switch (type) {
      'application/pdf' => 'pdf',
      'image/webp' => 'webp',
      'image/png' => 'png',
      'image/jpeg' => 'jpg',
      _ => throw const FormatException(),
    };
    return (Uint8List.fromList(response.data!), 'receipt-$proofId.$ext');
  }

  Future<void> requestFullRefund(
    String requestId,
    String occurrenceId,
    String reason,
    Uint8List? evidence,
    String? name,
  ) async {
    final form = FormData.fromMap({'reason': reason.trim()});
    if (evidence != null) {
      form.files.add(
        MapEntry('files', MultipartFile.fromBytes(evidence, filename: name)),
      );
    }
    await _dio.post<dynamic>(
      '/contracts/requests/$requestId/occurrences/$occurrenceId/refunds/request',
      data: form,
    );
  }

  Future<ApiResult<int>> getSchedulingPolicyLeadDays() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/contracts/requests/scheduling-policy',
      );
      final raw = response.data?['minimumLeadDays'];
      final leadDays = raw is num ? raw.toInt() : minimumInspectionLeadDays;
      return ApiResult.success(leadDays);
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<List<ServiceRequest>>> listRequests() async {
    try {
      final response = await _dio.get<dynamic>('/contracts/requests');
      final list = response.data is List
          ? response.data as List<dynamic>
          : const <dynamic>[];
      return ApiResult.success(
        list
            .map(
              (e) =>
                  ServiceRequest.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList(),
      );
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<ServiceRequest>> getRequest(String requestId) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/contracts/requests/$requestId',
      );
      return ApiResult.success(ServiceRequest.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<ServiceRequest>> createRequest(
    CreateServiceRequestInput input,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/contracts/requests',
        data: input.toJson(),
      );
      return ApiResult.success(ServiceRequest.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<ServiceRequest>> acceptQuote({
    required String requestId,
    required int quoteRowVersion,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/contracts/requests/$requestId/accept',
        data: {'quoteRowVersion': quoteRowVersion},
      );
      return ApiResult.success(ServiceRequest.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<ServiceRequest>> postMessage({
    required String requestId,
    required String body,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/contracts/requests/$requestId/messages',
        data: {'body': body},
      );
      return ApiResult.success(ServiceRequest.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<ServiceRequest>> markMessagesRead(String requestId) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/contracts/requests/$requestId/messages/read',
      );
      return ApiResult.success(ServiceRequest.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<Uint8List>> downloadSignedContractBytes(
    String requestId,
  ) async {
    try {
      final response = await _dio.get<List<int>>(
        '/contracts/requests/$requestId/signed-contract',
        options: Options(responseType: ResponseType.bytes),
      );
      return ApiResult.success(
        Uint8List.fromList(response.data ?? const <int>[]),
      );
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<double>> getDepositRatePolicy() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/contracts/requests/deposit-policy',
      );
      final raw = response.data?['depositRate'];
      return ApiResult.success(raw is num ? raw.toDouble() : 30.0);
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<SepayCheckoutDetails>> createDepositSepayLink(
    String requestId,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/contracts/requests/$requestId/deposit/sepay-link',
      );
      return ApiResult.success(SepayCheckoutDetails.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<void>> mockConfirmDepositSepayPayment(
    String requestId,
  ) async {
    try {
      await _dio.post<void>(
        '/contracts/requests/$requestId/deposit/sepay/mock-pay',
      );
      return const ApiResult.success(null);
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<VnpayCheckoutDetails>> createDepositVnpayUrl(
    String requestId,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/contracts/requests/$requestId/deposit/vnpay-url',
        queryParameters: const {'mobileClient': true},
      );
      return ApiResult.success(VnpayCheckoutDetails.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<ServiceRequest>> cancelUnpaidDepositOrder(
    String requestId,
  ) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/contracts/requests/$requestId/deposit/cancel-order',
      );
      return ApiResult.success(ServiceRequest.fromJson(response.data!));
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<ReportPaymentStatus>> checkDepositPaymentStatus(
    String requestId,
  ) async {
    final res = await getRequest(requestId);
    return switch (res) {
      ApiSuccess(:final data) => ApiResult.success(
        ReportPaymentStatus(
          paymentStatus: data.depositStatus == 'PAID' ? 'PAID' : 'PAYMENT_DUE',
          paid: data.depositStatus == 'PAID',
          reportAccepted: true,
          amount: data.depositAmount,
          orderCode: data.depositOrderCode,
          paymentMethod: data.depositMethod,
          paymentReference: data.depositReference,
        ),
      ),
      ApiError(:final failure) => ApiResult.failure(failure),
    };
  }

  Future<ApiResult<Uint8List>> downloadDepositReceiptBytes(
    String requestId,
  ) async {
    try {
      final response = await _dio.get<List<int>>(
        '/contracts/requests/$requestId/deposit/receipt',
        options: Options(responseType: ResponseType.bytes),
      );
      return ApiResult.success(
        Uint8List.fromList(response.data ?? const <int>[]),
      );
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }

  Future<ApiResult<CustomerFinanceHistoryPage>> getCustomerFinanceHistory({
    int page = 0,
    int size = 20,
    String? status,
    String? method,
    String? search,
  }) async {
    try {
      final params = <String, dynamic>{'page': page, 'size': size};
      if (status != null && status.isNotEmpty && status != 'ALL') {
        params['status'] = status;
      }
      if (method != null && method.isNotEmpty && method != 'ALL') {
        params['method'] = method;
      }
      if (search != null && search.trim().isNotEmpty) {
        params['search'] = search.trim();
      }
      final response = await _dio.get<Map<String, dynamic>>(
        '/contracts/requests/finance-history/customer',
        queryParameters: params,
      );
      return ApiResult.success(
        CustomerFinanceHistoryPage.fromJson(response.data!),
      );
    } on DioException catch (e) {
      return ApiResult.failure(mapDioError(e));
    }
  }
}

final contractRepositoryProvider = Provider<ContractRepository>((ref) {
  return ContractRepository(ref.watch(dioProvider));
});
