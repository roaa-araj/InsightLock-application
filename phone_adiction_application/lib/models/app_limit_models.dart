import 'package:hive_ce/hive.dart';

part 'app_limit_models.g.dart';

@HiveType(typeId: 60)
class AppLimit {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String packageName;

  @HiveField(2)
  final String appName;

  @HiveField(3)
  final Duration dailyLimit;

  @HiveField(4)
  final bool isEnabled;

  @HiveField(5)
  final DateTime createdAt;

  @HiveField(6)
  final DateTime? updatedAt;

  @HiveField(7)
  final String createdByUserId;

  @HiveField(8)
  final bool notifyWhenBlocked;

  @HiveField(9)
  final bool autoBlock;

  const AppLimit({
    required this.id,
    required this.packageName,
    required this.appName,
    required this.dailyLimit,
    required this.isEnabled,
    required this.createdAt,
    this.updatedAt,
    required this.createdByUserId,
    this.notifyWhenBlocked = true,
    this.autoBlock = true,
  });

  factory AppLimit.create({
    required String packageName,
    required String appName,
    required Duration dailyLimit,
    required String createdByUserId,
    bool notifyWhenBlocked = true,
    bool autoBlock = true,
  }) {
    return AppLimit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      packageName: packageName,
      appName: appName,
      dailyLimit: dailyLimit,
      isEnabled: true,
      createdAt: DateTime.now(),
      createdByUserId: createdByUserId,
      notifyWhenBlocked: notifyWhenBlocked,
      autoBlock: autoBlock,
    );
  }

  AppLimit copyWith({
    String? id,
    String? packageName,
    String? appName,
    Duration? dailyLimit,
    bool? isEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdByUserId,
    bool? notifyWhenBlocked,
    bool? autoBlock,
  }) {
    return AppLimit(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      dailyLimit: dailyLimit ?? this.dailyLimit,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdByUserId: createdByUserId ?? this.createdByUserId,
      notifyWhenBlocked: notifyWhenBlocked ?? this.notifyWhenBlocked,
      autoBlock: autoBlock ?? this.autoBlock,
    );
  }

  String get dailyLimitFormatted {
    final hours = dailyLimit.inHours;
    final minutes = dailyLimit.inMinutes.remainder(60);
    if (hours > 0) {
      return minutes > 0 ? '${hours}h ${minutes}m' : '${hours}h';
    }
    return '${minutes}m';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'packageName': packageName,
      'appName': appName,
      'dailyLimit': dailyLimit.inMinutes,
      'isEnabled': isEnabled,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'createdByUserId': createdByUserId,
      'notifyWhenBlocked': notifyWhenBlocked,
      'autoBlock': autoBlock,
    };
  }

  factory AppLimit.fromJson(Map<String, dynamic> json) {
    return AppLimit(
      id: json['id'] as String,
      packageName: json['packageName'] as String,
      appName: json['appName'] as String,
      dailyLimit: Duration(minutes: json['dailyLimit'] as int),
      isEnabled: json['isEnabled'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
      createdByUserId: json['createdByUserId'] as String,
      notifyWhenBlocked: json['notifyWhenBlocked'] as bool? ?? true,
      autoBlock: json['autoBlock'] as bool? ?? true,
    );
  }
}
