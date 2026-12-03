abstract interface class AccountInsightsService {
  Future<AccountInsight> analyzeAccount({
    required String accountId,
    required String period,
  });
}

class AccountInsight {
  final String analysis;
  final String dataMode;
  final String notice;

  const AccountInsight({
    required this.analysis,
    required this.dataMode,
    required this.notice,
  });

  factory AccountInsight.fromJson(Map<String, dynamic> json) {
    final analysis = json['analysis'];
    final dataMode = json['dataMode'];
    final notice = json['notice'];
    if (analysis is! String ||
        analysis.trim().isEmpty ||
        dataMode is! String ||
        dataMode != 'user-aggregated' ||
        notice is! String ||
        notice.trim().isEmpty) {
      throw const FormatException(
        'The insights response is not valid demo data.',
      );
    }

    return AccountInsight(
      analysis: analysis,
      dataMode: dataMode,
      notice: notice,
    );
  }
}
