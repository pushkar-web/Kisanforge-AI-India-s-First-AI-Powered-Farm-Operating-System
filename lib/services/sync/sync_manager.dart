/// KisanForge AI - Sync Manager
/// Background synchronization for offline-first architecture

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../data/models/sync_item.dart';
import '../../data/local/hive_storage.dart';
import '../../data/remote/api_client.dart';

/// Sync status enum
enum SyncStatus { idle, syncing, completed, failed, offline }

/// Sync Manager - handles background synchronization
class SyncManager {
  final HiveStorage _storage;
  final ApiClient _apiClient;
  final Connectivity _connectivity;

  StreamSubscription? _connectivitySubscription;
  Timer? _periodicSyncTimer;

  final _syncStatusController = StreamController<SyncStatus>.broadcast();
  Stream<SyncStatus> get syncStatus => _syncStatusController.stream;

  SyncStatus _currentStatus = SyncStatus.idle;
  SyncStatus get currentStatus => _currentStatus;

  SyncManager({
    required HiveStorage storage,
    required ApiClient apiClient,
    Connectivity? connectivity,
  })  : _storage = storage,
        _apiClient = apiClient,
        _connectivity = connectivity ?? Connectivity();

  /// Initialize sync manager
  Future<void> initialize() async {
    // Listen for connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _onConnectivityChanged,
    );

    // Start periodic sync (every 5 minutes when online)
    _periodicSyncTimer = Timer.periodic(
      const Duration(minutes: 5),
      (_) => syncPendingChanges(),
    );

    // Check initial connectivity and sync
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult != ConnectivityResult.none) {
      await syncPendingChanges();
    }
  }

  /// Handle connectivity changes
  void _onConnectivityChanged(ConnectivityResult result) {
    if (result != ConnectivityResult.none) {
      // Back online - trigger sync
      syncPendingChanges();
    } else {
      _updateStatus(SyncStatus.offline);
    }
  }

  /// Queue an item for synchronization
  Future<void> queueForSync(SyncItem item) async {
    await _storage.addToSyncQueue(item);
    debugPrint(
      'Queued for sync: ${item.operation} ${item.entityType}/${item.entityId}',
    );
  }

  /// Sync all pending changes
  Future<bool> syncPendingChanges() async {
    if (_currentStatus == SyncStatus.syncing) {
      return false;
    }

    // Check connectivity
    final connectivityResult = await _connectivity.checkConnectivity();
    if (connectivityResult == ConnectivityResult.none) {
      _updateStatus(SyncStatus.offline);
      return false;
    }

    _updateStatus(SyncStatus.syncing);

    try {
      final pendingItems = await _storage.getPendingSyncItems();

      if (pendingItems.isEmpty) {
        _updateStatus(SyncStatus.completed);
        return true;
      }

      debugPrint('Syncing ${pendingItems.length} pending items...');

      int successCount = 0;
      int failCount = 0;

      for (final item in pendingItems) {
        try {
          await _syncItem(item);
          // Mark as synced by updating with completed status
          final syncedItem = item.copyWith(status: 'completed');
          await _storage.updateSyncItem(syncedItem);
          successCount++;
        } catch (e) {
          debugPrint('Failed to sync item ${item.id}: $e');
          // Update retry count
          final failedItem = item.copyWith(
            retryCount: item.retryCount + 1,
            lastRetryAt: DateTime.now(),
            errorMessage: e.toString(),
          );
          await _storage.updateSyncItem(failedItem);
          failCount++;
        }
      }

      debugPrint('Sync complete: $successCount success, $failCount failed');

      _updateStatus(failCount > 0 ? SyncStatus.failed : SyncStatus.completed);
      return failCount == 0;
    } catch (e) {
      debugPrint('Sync error: $e');
      _updateStatus(SyncStatus.failed);
      return false;
    }
  }

  /// Sync a single item
  Future<void> _syncItem(SyncItem item) async {
    switch (item.operation) {
      case 'create':
        await _syncCreate(item);
        break;
      case 'update':
        await _syncUpdate(item);
        break;
      case 'delete':
        await _syncDelete(item);
        break;
    }
  }

  /// Sync create operation
  Future<void> _syncCreate(SyncItem item) async {
    final endpoint = _getEndpointForEntity(item.entityType);
    await _apiClient.post(endpoint, data: item.data);
  }

  /// Sync update operation
  Future<void> _syncUpdate(SyncItem item) async {
    final endpoint =
        '${_getEndpointForEntity(item.entityType)}/${item.entityId}';
    await _apiClient.put(endpoint, data: item.data);
  }

  /// Sync delete operation
  Future<void> _syncDelete(SyncItem item) async {
    final endpoint =
        '${_getEndpointForEntity(item.entityType)}/${item.entityId}';
    await _apiClient.delete(endpoint);
  }

  /// Get API endpoint for entity type
  String _getEndpointForEntity(String entityType) {
    switch (entityType) {
      case 'farm':
        return '/farms';
      case 'crop_health':
        return '/crop-health';
      case 'market_listing':
        return '/market/listings';
      case 'loan_application':
        return '/finance/loans';
      default:
        return '/$entityType';
    }
  }

  /// Update sync status
  void _updateStatus(SyncStatus status) {
    _currentStatus = status;
    _syncStatusController.add(status);
  }

  /// Get pending sync count
  Future<int> getPendingSyncCount() async {
    final items = await _storage.getPendingSyncItems();
    return items.length;
  }

  /// Clear all synced items
  Future<void> clearSyncedItems() async {
    final box = await _storage.syncBox;
    final syncedItems =
        box.values.where((item) => item.status == 'completed').toList();
    for (final item in syncedItems) {
      await _storage.removeSyncItem(item.id);
    }
  }

  /// Force retry failed items
  Future<void> retryFailedItems() async {
    final box = await _storage.syncBox;
    final failedItems =
        box.values.where((item) => item.retryCount > 3).toList();
    for (final item in failedItems) {
      final resetItem = item.copyWith(retryCount: 0, status: 'pending');
      await _storage.updateSyncItem(resetItem);
    }
    await syncPendingChanges();
  }

  /// Dispose resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _periodicSyncTimer?.cancel();
    _syncStatusController.close();
  }
}
