class CustomerDepositHistoryItem {
  const CustomerDepositHistoryItem({
    required this.requestId,
    required this.currency,
    this.requestDescription,
    this.assetId,
    this.assetName,
    this.depositRate,
    this.amount,
    this.depositMethod,
    this.reference,
    this.receiptFileName,
    this.confirmedAt,
  });

  factory CustomerDepositHistoryItem.fromJson(Map<String, dynamic> json) {
    return CustomerDepositHistoryItem(
      requestId: (json['requestId'] as String?) ?? '',
      requestDescription: json['requestDescription'] as String?,
      assetId: json['assetId'] as String?,
      assetName: json['assetName'] as String?,
      currency: (json['currency'] as String?) ?? 'VND',
      depositRate: (json['depositRate'] as num?)?.toDouble(),
      amount: (json['amount'] as num?)?.toDouble(),
      depositMethod: json['depositMethod'] as String?,
      reference: json['reference'] as String?,
      receiptFileName: json['receiptFileName'] as String?,
      confirmedAt: json['confirmedAt'] as String?,
    );
  }

  final String requestId;
  final String? requestDescription;
  final String? assetId;
  final String? assetName;
  final String currency;
  final double? depositRate;
  final double? amount;
  final String? depositMethod;
  final String? reference;
  final String? receiptFileName;
  final String? confirmedAt;
}

class CustomerFinanceHistoryItem {
  const CustomerFinanceHistoryItem({
    required this.occurrenceId,
    required this.requestId,
    required this.occurrenceIndex,
    required this.currency,
    required this.status,
    this.requestDescription,
    this.assetId,
    this.assetName,
    this.counterpartyName,
    this.amount,
    this.paymentMethod,
    this.reference,
    this.confirmedAt,
  });

  factory CustomerFinanceHistoryItem.fromJson(Map<String, dynamic> json) {
    return CustomerFinanceHistoryItem(
      occurrenceId: (json['occurrenceId'] as String?) ?? '',
      requestId: (json['requestId'] as String?) ?? '',
      occurrenceIndex: (json['occurrenceIndex'] as num?)?.toInt() ?? 1,
      requestDescription: json['requestDescription'] as String?,
      assetId: json['assetId'] as String?,
      assetName: json['assetName'] as String?,
      counterpartyName: json['counterpartyName'] as String?,
      currency: (json['currency'] as String?) ?? 'VND',
      amount: (json['amount'] as num?)?.toDouble(),
      status: (json['status'] as String?) ?? 'PENDING',
      paymentMethod: json['paymentMethod'] as String?,
      reference: json['reference'] as String?,
      confirmedAt: json['confirmedAt'] as String?,
    );
  }

  final String occurrenceId;
  final String requestId;
  final int occurrenceIndex;
  final String? requestDescription;
  final String? assetId;
  final String? assetName;
  final String? counterpartyName;
  final String currency;
  final double? amount;
  final String status;
  final String? paymentMethod;
  final String? reference;
  final String? confirmedAt;
}

class CustomerFinanceHistoryPage {
  const CustomerFinanceHistoryPage({
    required this.content,
    required this.totalElements,
    required this.page,
    required this.size,
    this.contractDeposits = const <CustomerDepositHistoryItem>[],
    this.pendingItems = const <CustomerFinanceHistoryItem>[],
  });

  factory CustomerFinanceHistoryPage.fromJson(Map<String, dynamic> json) {
    final contentRaw = json['content'];
    final depositsRaw = json['contractDeposits'];
    final pendingRaw = json['pendingItems'];
    return CustomerFinanceHistoryPage(
      content: contentRaw is List
          ? contentRaw
                .map(
                  (e) => CustomerFinanceHistoryItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <CustomerFinanceHistoryItem>[],
      totalElements: (json['totalElements'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 20,
      contractDeposits: depositsRaw is List
          ? depositsRaw
                .map(
                  (e) => CustomerDepositHistoryItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <CustomerDepositHistoryItem>[],
      pendingItems: pendingRaw is List
          ? pendingRaw
                .map(
                  (e) => CustomerFinanceHistoryItem.fromJson(
                    Map<String, dynamic>.from(e as Map),
                  ),
                )
                .toList()
          : const <CustomerFinanceHistoryItem>[],
    );
  }

  final List<CustomerFinanceHistoryItem> content;
  final int totalElements;
  final int page;
  final int size;
  final List<CustomerDepositHistoryItem> contractDeposits;
  final List<CustomerFinanceHistoryItem> pendingItems;
}
