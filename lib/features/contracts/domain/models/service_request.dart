class ServiceRequestMessage {
  const ServiceRequestMessage({
    required this.id,
    required this.authorUserId,
    required this.body,
    required this.createdAt,
    this.authorName,
    this.authorRole,
    this.readAt,
  });

  factory ServiceRequestMessage.fromJson(Map<String, dynamic> json) {
    return ServiceRequestMessage(
      id: json['id'] as String,
      authorUserId: (json['authorUserId'] as String?) ?? '',
      authorName: json['authorName'] as String?,
      authorRole: json['authorRole'] as String?,
      body: (json['body'] as String?) ?? '',
      createdAt: (json['createdAt'] as String?) ?? '',
      readAt: json['readAt'] as String?,
    );
  }

  final String id;
  final String authorUserId;
  final String? authorName;
  final String? authorRole;
  final String body;
  final String createdAt;
  final String? readAt;
}

class QuoteLineItem {
  const QuoteLineItem({
    required this.itemLabel,
    required this.unitPriceVnd,
    required this.quantity,
    this.id,
    this.assetId,
    this.unitLabel,
    this.lineTotalVnd,
    this.minPhotos,
    this.minVideos,
  });

  factory QuoteLineItem.fromJson(Map<String, dynamic> json) {
    return QuoteLineItem(
      id: json['id'] as String?,
      assetId: json['assetId'] as String?,
      itemLabel: (json['itemLabel'] as String?) ?? '',
      unitLabel: json['unitLabel'] as String?,
      unitPriceVnd: (json['unitPriceVnd'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      lineTotalVnd: (json['lineTotalVnd'] as num?)?.toDouble(),
      minPhotos: (json['minPhotos'] as num?)?.toInt(),
      minVideos: (json['minVideos'] as num?)?.toInt(),
    );
  }

  final String? id;
  final String? assetId;
  final String itemLabel;
  final String? unitLabel;
  final double unitPriceVnd;
  final int quantity;
  final double? lineTotalVnd;
  final int? minPhotos;
  final int? minVideos;

  double get resolvedTotal => lineTotalVnd ?? (unitPriceVnd * quantity);

  String formatDisplayLabel() {
    final trimmedUnit = unitLabel?.trim() ?? '';
    if (trimmedUnit.isNotEmpty) {
      return '$itemLabel ($quantity $trimmedUnit)';
    }
    return quantity > 1 ? '$itemLabel ×$quantity' : itemLabel;
  }
}

class AssetQuoteBreakdown {
  const AssetQuoteBreakdown({
    required this.assetId,
    required this.itemsSubtotalVnd,
    required this.sharedAllocatedVnd,
    required this.totalVnd,
    required this.itemCount,
    this.assetName,
    this.assetCode,
  });

  factory AssetQuoteBreakdown.fromJson(Map<String, dynamic> json) {
    return AssetQuoteBreakdown(
      assetId: (json['assetId'] as String?) ?? '',
      assetName: json['assetName'] as String?,
      assetCode: json['assetCode'] as String?,
      itemsSubtotalVnd: (json['itemsSubtotalVnd'] as num?)?.toDouble() ?? 0,
      sharedAllocatedVnd: (json['sharedAllocatedVnd'] as num?)?.toDouble() ?? 0,
      totalVnd: (json['totalVnd'] as num?)?.toDouble() ?? 0,
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
    );
  }

  final String assetId;
  final String? assetName;
  final String? assetCode;
  final double itemsSubtotalVnd;
  final double sharedAllocatedVnd;
  final double totalVnd;
  final int itemCount;
}

class ServiceRequestAssetSummary {
  const ServiceRequestAssetSummary({
    required this.assetId,
    this.assetName,
    this.assetCode,
    this.assetLocationText,
    this.categoryId,
    this.structureHeightMeters,
    this.footprintAreaSquareMeters,
    this.inspectionItems = const <String>[],
  });

  factory ServiceRequestAssetSummary.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['inspectionItems'];
    return ServiceRequestAssetSummary(
      assetId: (json['assetId'] as String?) ?? '',
      assetName: json['assetName'] as String?,
      assetCode: json['assetCode'] as String?,
      assetLocationText: json['assetLocationText'] as String?,
      categoryId: json['categoryId'] as String?,
      structureHeightMeters: (json['structureHeightMeters'] as num?)
          ?.toDouble(),
      footprintAreaSquareMeters: (json['footprintAreaSquareMeters'] as num?)
          ?.toDouble(),
      inspectionItems: itemsRaw is List
          ? itemsRaw.map((e) => e.toString()).toList()
          : const <String>[],
    );
  }

  final String assetId;
  final String? assetName;
  final String? assetCode;
  final String? assetLocationText;
  final String? categoryId;
  final double? structureHeightMeters;
  final double? footprintAreaSquareMeters;
  final List<String> inspectionItems;
}

class ServiceRequestQuote {
  const ServiceRequestQuote({
    required this.id,
    required this.scopeSnapshot,
    required this.firstOccurrenceStartAt,
    required this.firstOccurrenceEndAt,
    required this.inspectorId,
    required this.droneId,
    required this.pricePerOccurrenceUsd,
    required this.rowVersion,
    required this.createdAt,
    required this.updatedAt,
    this.currency,
    this.pricePerOccurrenceVnd,
    this.cycleTotalVnd,
    this.perAssetPricing = false,
    this.assetBreakdowns = const <AssetQuoteBreakdown>[],
    this.lineItems = const <QuoteLineItem>[],
  });

  factory ServiceRequestQuote.fromJson(Map<String, dynamic> json) {
    final itemsRaw = json['lineItems'];
    final breakdownsRaw = json['assetBreakdowns'];
    return ServiceRequestQuote(
      id: json['id'] as String,
      scopeSnapshot: (json['scopeSnapshot'] as String?) ?? '',
      firstOccurrenceStartAt: (json['firstOccurrenceStartAt'] as String?) ?? '',
      firstOccurrenceEndAt: (json['firstOccurrenceEndAt'] as String?) ?? '',
      inspectorId: (json['inspectorId'] as String?) ?? '',
      droneId: (json['droneId'] as String?) ?? '',
      currency: json['currency'] as String?,
      pricePerOccurrenceVnd: (json['pricePerOccurrenceVnd'] as num?)
          ?.toDouble(),
      pricePerOccurrenceUsd:
          (json['pricePerOccurrenceUsd'] as num?)?.toDouble() ?? 0,
      cycleTotalVnd: (json['cycleTotalVnd'] as num?)?.toDouble(),
      perAssetPricing: (json['perAssetPricing'] as bool?) ?? false,
      rowVersion: (json['rowVersion'] as num?)?.toInt() ?? 0,
      createdAt: (json['createdAt'] as String?) ?? '',
      updatedAt: (json['updatedAt'] as String?) ?? '',
      assetBreakdowns: breakdownsRaw is List
          ? breakdownsRaw
                .map(
                  (e) => AssetQuoteBreakdown.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <AssetQuoteBreakdown>[],
      lineItems: itemsRaw is List
          ? itemsRaw
                .map(
                  (e) => QuoteLineItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <QuoteLineItem>[],
    );
  }

  final String id;
  final String scopeSnapshot;
  final String firstOccurrenceStartAt;
  final String firstOccurrenceEndAt;
  final String inspectorId;
  final String droneId;
  final String? currency;
  final double? pricePerOccurrenceVnd;
  final double pricePerOccurrenceUsd;
  final double? cycleTotalVnd;
  final bool perAssetPricing;
  final int rowVersion;
  final String createdAt;
  final String updatedAt;
  final List<AssetQuoteBreakdown> assetBreakdowns;
  final List<QuoteLineItem> lineItems;

  double resolveCycleTotalVnd(int buildingCount) {
    if (cycleTotalVnd != null && cycleTotalVnd! > 0) {
      return cycleTotalVnd!;
    }
    if (assetBreakdowns.isNotEmpty) {
      final sum = assetBreakdowns.fold<double>(0, (acc, b) => acc + b.totalVnd);
      if (sum > 0) return sum;
    }
    if (perAssetPricing && lineItems.isNotEmpty) {
      return lineItems.fold<double>(0, (sum, item) => sum + item.resolvedTotal);
    }
    final unit = pricePerOccurrenceVnd ?? pricePerOccurrenceUsd;
    final count = buildingCount < 1 ? 1 : buildingCount;
    return unit * count;
  }
}

class ServiceRequestOccurrence {
  const ServiceRequestOccurrence({
    required this.id,
    required this.occurrenceIndex,
    required this.plannedStartAt,
    required this.plannedEndAt,
    required this.status,
    this.inspectorId,
    this.droneId,
    this.inspectionId,
    this.assignedAt,
    this.totalPrice,
    this.depositAllocatedAmount,
    this.paymentStatus,
    this.reportAcceptedAt,
    this.assetId,
    this.assetName,
    this.assetCode,
  });

  factory ServiceRequestOccurrence.fromJson(Map<String, dynamic> json) {
    return ServiceRequestOccurrence(
      id: json['id'] as String,
      occurrenceIndex: (json['occurrenceIndex'] as num?)?.toInt() ?? 1,
      plannedStartAt: (json['plannedStartAt'] as String?) ?? '',
      plannedEndAt: (json['plannedEndAt'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'PENDING_ASSIGNMENT',
      inspectorId: json['inspectorId'] as String?,
      droneId: json['droneId'] as String?,
      inspectionId: json['inspectionId'] as String?,
      assignedAt: json['assignedAt'] as String?,
      totalPrice: (json['totalPrice'] as num?)?.toDouble(),
      depositAllocatedAmount: (json['depositAllocatedAmount'] as num?)
          ?.toDouble(),
      paymentStatus: json['paymentStatus'] as String?,
      reportAcceptedAt: json['reportAcceptedAt'] as String?,
      assetId: json['assetId'] as String?,
      assetName: json['assetName'] as String?,
      assetCode: json['assetCode'] as String?,
    );
  }

  final String id;
  final int occurrenceIndex;
  final String plannedStartAt;
  final String plannedEndAt;
  final String status;
  final String? inspectorId;
  final String? droneId;
  final String? inspectionId;
  final String? assignedAt;
  final double? totalPrice;
  final double? depositAllocatedAmount;
  final String? paymentStatus;
  final String? reportAcceptedAt;
  final String? assetId;
  final String? assetName;
  final String? assetCode;
}

class ServiceRequest {
  const ServiceRequest({
    required this.id,
    required this.ownerCustomerId,
    required this.assetId,
    required this.description,
    required this.requestedFrom,
    required this.requestedUntil,
    required this.timezone,
    required this.windowStart,
    required this.windowEnd,
    required this.requestType,
    required this.status,
    required this.createdAt,
    this.recurrenceUnit,
    this.recurrenceInterval,
    this.occurrenceCount,
    this.recurrenceEndDate,
    this.acceptedQuoteId,
    this.acceptedAt,
    this.contractFileName,
    this.contractContentType,
    this.contractSizeBytes,
    this.contractUploadedAt,
    this.depositRate,
    this.depositStatus,
    this.depositAmount,
    this.depositMethod,
    this.depositOrderCode,
    this.depositReference,
    this.depositNote,
    this.depositReceiptFileName,
    this.depositReceiptContentType,
    this.depositConfirmedAt,
    this.currentQuote,
    this.occurrences = const <ServiceRequestOccurrence>[],
    this.messages = const <ServiceRequestMessage>[],
    this.assetIds = const <String>[],
    this.requestAssets = const <ServiceRequestAssetSummary>[],
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    final quoteRaw = json['currentQuote'];
    final occRaw = json['occurrences'];
    final msgRaw = json['messages'];
    final assetIdsRaw = json['assetIds'];
    final requestAssetsRaw = json['requestAssets'];
    return ServiceRequest(
      id: json['id'] as String,
      ownerCustomerId: (json['ownerCustomerId'] as String?) ?? '',
      assetId: (json['assetId'] as String?) ?? '',
      assetIds: assetIdsRaw is List
          ? assetIdsRaw.map((e) => e.toString()).toList()
          : const <String>[],
      requestAssets: requestAssetsRaw is List
          ? requestAssetsRaw
                .map(
                  (e) => ServiceRequestAssetSummary.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <ServiceRequestAssetSummary>[],
      description: (json['description'] as String?) ?? '',
      requestedFrom: (json['requestedFrom'] as String?) ?? '',
      requestedUntil: (json['requestedUntil'] as String?) ?? '',
      timezone: (json['timezone'] as String?) ?? 'Asia/Ho_Chi_Minh',
      windowStart: (json['windowStart'] as String?) ?? '08:00',
      windowEnd: (json['windowEnd'] as String?) ?? '17:00',
      requestType: (json['requestType'] as String?) ?? 'ONE_TIME',
      recurrenceUnit: json['recurrenceUnit'] as String?,
      recurrenceInterval: (json['recurrenceInterval'] as num?)?.toInt(),
      occurrenceCount: (json['occurrenceCount'] as num?)?.toInt(),
      recurrenceEndDate: json['recurrenceEndDate'] as String?,
      status: (json['status'] as String?) ?? 'OPEN',
      acceptedQuoteId: json['acceptedQuoteId'] as String?,
      acceptedAt: json['acceptedAt'] as String?,
      contractFileName: json['contractFileName'] as String?,
      contractContentType: json['contractContentType'] as String?,
      contractSizeBytes: (json['contractSizeBytes'] as num?)?.toInt(),
      contractUploadedAt: json['contractUploadedAt'] as String?,
      depositRate: (json['depositRate'] as num?)?.toDouble(),
      depositStatus: json['depositStatus'] as String?,
      depositAmount: (json['depositAmount'] as num?)?.toDouble(),
      depositMethod: json['depositMethod'] as String?,
      depositOrderCode: (json['depositOrderCode'] as num?)?.toInt(),
      depositReference: json['depositReference'] as String?,
      depositNote: json['depositNote'] as String?,
      depositReceiptFileName: json['depositReceiptFileName'] as String?,
      depositReceiptContentType: json['depositReceiptContentType'] as String?,
      depositConfirmedAt: json['depositConfirmedAt'] as String?,
      createdAt: (json['createdAt'] as String?) ?? '',
      currentQuote: quoteRaw is Map
          ? ServiceRequestQuote.fromJson(Map<String, dynamic>.from(quoteRaw))
          : null,
      occurrences: occRaw is List
          ? occRaw
                .map(
                  (e) => ServiceRequestOccurrence.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <ServiceRequestOccurrence>[],
      messages: msgRaw is List
          ? msgRaw
                .map(
                  (e) => ServiceRequestMessage.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <ServiceRequestMessage>[],
    );
  }

  final String id;
  final String ownerCustomerId;
  final String assetId;
  final String description;
  final String requestedFrom;
  final String requestedUntil;
  final String timezone;
  final String windowStart;
  final String windowEnd;
  final String requestType;
  final String? recurrenceUnit;
  final int? recurrenceInterval;
  final int? occurrenceCount;
  final String? recurrenceEndDate;
  final String status;
  final String? acceptedQuoteId;
  final String? acceptedAt;
  final String? contractFileName;
  final String? contractContentType;
  final int? contractSizeBytes;
  final String? contractUploadedAt;
  final double? depositRate;
  final String? depositStatus;
  final double? depositAmount;
  final String? depositMethod;
  final int? depositOrderCode;
  final String? depositReference;
  final String? depositNote;
  final String? depositReceiptFileName;
  final String? depositReceiptContentType;
  final String? depositConfirmedAt;
  final String createdAt;
  final ServiceRequestQuote? currentQuote;
  final List<ServiceRequestOccurrence> occurrences;
  final List<ServiceRequestMessage> messages;
  final List<String> assetIds;
  final List<ServiceRequestAssetSummary> requestAssets;

  /// Matches frontend `getEffectiveRequestStatus`: elevates OPEN -> ASSIGNED when
  /// occurrences are active, and marks CANCELLED when all occurrences are cancelled.
  String get effectiveStatus {
    if (occurrences.isNotEmpty &&
        occurrences.every((o) => o.status == 'CANCELLED')) {
      return 'CANCELLED';
    }
    if (status == 'OPEN' &&
        occurrences.any(
          (o) => o.status == 'ASSIGNED' || o.status == 'COMPLETED',
        )) {
      return 'ASSIGNED';
    }
    return status;
  }

  int unreadCountForUser(String? currentUserId) {
    return messages
        .where((m) => m.readAt == null && m.authorUserId != currentUserId)
        .length;
  }

  double resolveDepositRate({double fallbackRate = 30}) =>
      depositRate ?? fallbackRate;

  double computeContractTotalVnd() {
    final activeOccurrences = occurrences
        .where((o) => o.status != 'CANCELLED')
        .toList();
    final occSum = activeOccurrences.fold<double>(
      0,
      (sum, occ) => sum + (occ.totalPrice ?? 0),
    );
    if (occSum > 0) return occSum;
    final buildingCount = requestAssets.isNotEmpty
        ? requestAssets.length
        : (assetIds.isNotEmpty ? assetIds.length : 1);
    final cycles = requestType == 'RECURRING' ? (occurrenceCount ?? 1) : 1;
    if (currentQuote != null &&
        (currentQuote!.perAssetPricing ||
            (currentQuote!.cycleTotalVnd != null &&
                currentQuote!.cycleTotalVnd! > 0) ||
            currentQuote!.assetBreakdowns.isNotEmpty)) {
      return currentQuote!.resolveCycleTotalVnd(buildingCount) * cycles;
    }
    final unit =
        currentQuote?.pricePerOccurrenceVnd ??
        currentQuote?.pricePerOccurrenceUsd ??
        0;
    final count = activeOccurrences.isNotEmpty
        ? activeOccurrences.length
        : cycles * buildingCount;
    return unit * count;
  }

  double computeDepositAmount({double fallbackRate = 30}) {
    if (depositAmount != null) return depositAmount!;
    final total = computeContractTotalVnd();
    final rate = resolveDepositRate(fallbackRate: fallbackRate);
    return (total * rate / 100).roundToDouble();
  }

  /// Electronic (SEPAY/VNPAY) or waived deposits unlock dispatch immediately on PAID.
  bool get isDepositClearedForDispatch {
    return depositStatus == null || depositStatus == 'PAID';
  }
}

class CreateServiceRequestInput {
  const CreateServiceRequestInput({
    required this.assetId,
    required this.requestedFrom,
    required this.requestType,
    this.assetIds = const <String>[],
    this.sourceInspectionId,
    this.description,
    this.requestedUntil,
    this.timezone = 'Asia/Ho_Chi_Minh',
    this.windowStart = '08:00',
    this.windowEnd = '17:00',
    this.recurrenceUnit,
    this.recurrenceInterval,
    this.occurrenceCount,
  });

  final String assetId;
  final List<String> assetIds;
  final String? sourceInspectionId;
  final String? description;
  final String requestedFrom;
  final String? requestedUntil;
  final String timezone;
  final String windowStart;
  final String windowEnd;
  final String requestType;
  final String? recurrenceUnit;
  final int? recurrenceInterval;
  final int? occurrenceCount;

  Map<String, dynamic> toJson() => {
    'assetId': assetId,
    if (assetIds.isNotEmpty) 'assetIds': assetIds,
    if (sourceInspectionId != null && sourceInspectionId!.isNotEmpty)
      'sourceInspectionId': sourceInspectionId,
    if (description != null && description!.isNotEmpty)
      'description': description,
    'requestedFrom': requestedFrom,
    if (requestedUntil != null && requestedUntil!.isNotEmpty)
      'requestedUntil': requestedUntil,
    'timezone': timezone,
    'windowStart': windowStart,
    'windowEnd': windowEnd,
    'requestType': requestType,
    if (recurrenceUnit != null) 'recurrenceUnit': recurrenceUnit,
    if (recurrenceInterval != null) 'recurrenceInterval': recurrenceInterval,
    if (occurrenceCount != null) 'occurrenceCount': occurrenceCount,
  };
}
