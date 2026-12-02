import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import 'pending_scan.dart';
import 'scan_models.dart';

abstract class ScanRepository {
  /// Uploads a photo. Safe to call again for the same [PendingScan] (idempotent on the server).
  Future<ScanResult> upload(PendingScan scan);

  /// Current state. On serverless hosting this request also runs the AI step, so it can take a while.
  Future<ScanResult> get(String scanId);

  Future<List<ScanResult>> recent({int limit = 10});

  Future<ConfirmationResult> confirm(String scanId, ScanChoice choice, {required String idempotencyKey});

  Future<Encounter> encounter(String encounterId);

  /// decision: `collect` or `release`.
  Future<DecisionResult> decide(String encounterId, String decision, {required String idempotencyKey});
}

class ApiScanRepository implements ScanRepository {
  ApiScanRepository(this._api);

  final ApiClient _api;

  static const _aiTimeout = Duration(seconds: 90);

  @override
  Future<ScanResult> upload(PendingScan scan) async {
    final form = FormData.fromMap({
      'image': await MultipartFile.fromFile(scan.photoPath, filename: 'scan.jpg', contentType: DioMediaType('image', 'jpeg')),
      'client_uuid': scan.clientUuid,
      'captured_at': scan.capturedAt.toUtc().toIso8601String(),
      'encounter_type': scan.encounterType,
    });
    final body = await _api.post('/scans', data: form, idempotencyKey: scan.idempotencyKey, timeout: const Duration(seconds: 60));
    return ScanResult.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<ScanResult> get(String scanId) async =>
      ScanResult.fromJson((await _api.get('/scans/$scanId', timeout: _aiTimeout))['data'] as Map<String, dynamic>);

  @override
  Future<List<ScanResult>> recent({int limit = 10}) async {
    final body = await _api.get('/scans', query: {'limit': limit});
    return (body['data'] as List).cast<Map<String, dynamic>>().map(ScanResult.fromJson).toList();
  }

  @override
  Future<ConfirmationResult> confirm(String scanId, ScanChoice choice, {required String idempotencyKey}) async {
    final body = await _api.post('/scans/$scanId/confirmation', data: choice.toJson(), idempotencyKey: idempotencyKey);
    return ConfirmationResult.fromJson(body['data'] as Map<String, dynamic>);
  }

  @override
  Future<Encounter> encounter(String encounterId) async =>
      Encounter.fromJson((await _api.get('/encounters/$encounterId'))['data'] as Map<String, dynamic>);

  @override
  Future<DecisionResult> decide(String encounterId, String decision, {required String idempotencyKey}) async {
    final body = await _api.post('/encounters/$encounterId/decision', data: {'decision': decision}, idempotencyKey: idempotencyKey);
    return DecisionResult.fromJson(body['data'] as Map<String, dynamic>);
  }
}
