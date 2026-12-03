import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../data/datasources/account_insights_remote_data_source.dart';
import '../../domain/entities/account_insight.dart';

final accountInsightsServiceProvider = Provider<AccountInsightsService>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return AccountInsightsRemoteDataSource(
    auth: FirebaseAuth.instance,
    client: client,
    baseUrl: const String.fromEnvironment('MCP_API_BASE_URL'),
  );
});
