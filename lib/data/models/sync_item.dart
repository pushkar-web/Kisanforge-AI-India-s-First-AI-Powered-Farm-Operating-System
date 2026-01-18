/// KisanForge AI - Sync Item Model
/// Offline sync queue item

import 'package:hive/hive.dart';
import '../../core/constants/app_constants.dart';

part 'sync_item.g.dart';

@HiveType(typeId: HiveTypeIds.syncItem)
class SyncItem extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String entityType; // farm, crop_health, market_listing, etc.

  @HiveField(2)
  final String entityId;

  @HiveField(3)
  final String operation; // create, update, delete

  @HiveField(4)
  final Map<String, dynamic> data;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final int retryCount;

  @HiveField(7)
  final DateTime? lastRetryAt;

  @HiveField(8)
  final String? errorMessage;

  @HiveField(9)
  final String status; // pending, syncing, completed, failed

  @HiveField(10)
  final int priority; // 1 = highest

  SyncItem({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.operation,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
    this.lastRetryAt,
    this.errorMessage,
    this.status = 'pending',
    this.priority = 5,
  });

  factory SyncItem.fromJson(Map<String, dynamic> json) {
    return SyncItem(
      id: json['id'] as String,
      entityType: json['entityType'] as String,
      entityId: json['entityId'] as String,
      operation: json['operation'] as String,
      data: json['data'] as Map<String, dynamic>,
      createdAt: DateTime.parse(json['createdAt'] as String),
      retryCount: json['retryCount'] as int? ?? 0,
      lastRetryAt:
          json['lastRetryAt'] != null
              ? DateTime.parse(json['lastRetryAt'] as String)
              : null,
      errorMessage: json['errorMessage'] as String?,
      status: json['status'] as String? ?? 'pending',
      priority: json['priority'] as int? ?? 5,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'entityType': entityType,
      'entityId': entityId,
      'operation': operation,
      'data': data,
      'createdAt': createdAt.toIso8601String(),
      'retryCount': retryCount,
      'lastRetryAt': lastRetryAt?.toIso8601String(),
      'errorMessage': errorMessage,
      'status': status,
      'priority': priority,
    };
  }

  SyncItem copyWith({
    String? id,
    String? entityType,
    String? entityId,
    String? operation,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    int? retryCount,
    DateTime? lastRetryAt,
    String? errorMessage,
    String? status,
    int? priority,
  }) {
    return SyncItem(
      id: id ?? this.id,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      operation: operation ?? this.operation,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
      lastRetryAt: lastRetryAt ?? this.lastRetryAt,
      errorMessage: errorMessage ?? this.errorMessage,
      status: status ?? this.status,
      priority: priority ?? this.priority,
    );
  }

  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';
  bool get canRetry => retryCount < 5;
  bool get isHighPriority => priority <= 2;
}
