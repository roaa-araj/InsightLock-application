import 'package:hive_ce/hive.dart';
import 'package:installed_apps/app_category.dart';

part 'usage_models.g.dart';

@HiveType(typeId: 0)
class AppUsageInfo {
  @HiveField(0)
  final String? packageName;

  @HiveField(1)
  final int? totalTimeInForeground;

  @HiveField(2)
  final int? firstTimeStamp;

  @HiveField(3)
  final int? lastTimeStamp;

  // @HiveField(4)
  // final int? totalTimeVisible;
  @HiveField(4)
  final String? appName;

  @HiveField(5)
  final int? lastTimeUsed;
  @HiveField(6)
  final AppCategory? category;
  @HiveField(7)
  bool? isBlocked = false;

  AppUsageInfo({
    this.packageName,
    this.totalTimeInForeground,
    this.firstTimeStamp,
    this.lastTimeStamp,
    this.appName,
    //this.totalTimeVisible,
    this.lastTimeUsed,
    this.category,
    this.isBlocked,
  });

  factory AppUsageInfo.fromMap(Map<String, dynamic> map) {
    return AppUsageInfo(
      packageName: map['packageName'] as String?,
      totalTimeInForeground: map['totalTimeInForeground'] as int?,
      firstTimeStamp: map['firstTimeStamp'] as int?,
      lastTimeStamp: map['lastTimeStamp'] as int?,
      appName: map['appName'] as String?,
      //  totalTimeVisible: map['totalTimeVisible'] as int?,
      lastTimeUsed: map['lastTimeUsed'] as int?,
      category: map['category'] as AppCategory?,
      isBlocked: map['isBlocked'] as bool?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'packageName': packageName,
      'totalTimeInForeground': totalTimeInForeground,
      'firstTimeStamp': firstTimeStamp,
      'lastTimeStamp': lastTimeStamp,
      'appName': appName,
      //'totalTimeVisible': totalTimeVisible,
      'lastTimeUsed': lastTimeUsed,
      'category': category,
      'isBlocked': isBlocked,
    };
  }

  @override
  String toString() {
    return 'AppUsageInfo(packageName: $packageName, totalTimeInForeground: $totalTimeInForeground)';
  }
}

@HiveType(typeId: 1)
class DailyUsage {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final Duration totalScreenTime;

  @HiveField(2)
  final int appLaunches;

  @HiveField(3)
  final Map<String, Duration> appUsage;

  const DailyUsage({
    required this.date,
    required this.totalScreenTime,
    required this.appLaunches,
    required this.appUsage,
  });

  factory DailyUsage.fromMap(Map<String, dynamic> map) {
    return DailyUsage(
      date: DateTime.parse(map['date'] as String),
      totalScreenTime: Duration(milliseconds: map['totalScreenTime'] as int),
      appLaunches: map['appLaunches'] as int,
      appUsage: Map<String, Duration>.from(
        (map['appUsage'] as Map<String, dynamic>).map(
          (key, value) => MapEntry(key, Duration(milliseconds: value as int)),
        ),
      ),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': date.toIso8601String(),
      'totalScreenTime': totalScreenTime.inMilliseconds,
      'appLaunches': appLaunches,
      'appUsage': appUsage.map(
        (key, value) => MapEntry(key, value.inMilliseconds),
      ),
    };
  }
}
@HiveType(typeId: 30)
class BlockedApp extends HiveObject {
  @HiveField(0)
  final String packageName;

  BlockedApp({required this.packageName});
}
// enum AppCategory {
//   @HiveField(0)
//   socialMedia,
//   @HiveField(1)
//   gaming,
//   @HiveField(2)
//   productivity,
//   @HiveField(3)
//   entertainment,
//   @HiveField(4)
//   education,
//   @HiveField(5)
//   utilities,
//   @HiveField(6)
//   other,
// }
// //
// // @HiveType(typeId: 2)
// // class UserInfo {
// //   @HiveField(0)
// //   final String userName;
// //
// //   @HiveField(1)
// //   final String userEmail;
// //
// //   @HiveField(2)
// //   final bool isAdult;
// //
// //   @HiveField(3)
// //   final bool isParent;
// //
// //   @HiveField(4)
// //   final String? relatedAccountKey;
// //
// //   const UserInfo({
// //     required this.userName,
// //     required this.userEmail,
// //     required this.isAdult,
// //     required this.isParent,
// //     this.relatedAccountKey,
// //   });
// //
// //   factory UserInfo.fromMap(Map<String, dynamic> map) {
// //     return UserInfo(
// //       userName: map['userName'] as String,
// //       userEmail: map['userEmail'] as String,
// //       isAdult: map['isAdult'] as bool,
// //       isParent: map['isParent'] as bool,
// //       relatedAccountKey: map['relatedAccountKey'] as String?,
// //     );
// //   }
// //
// //   Map<String, dynamic> toMap() {
// //     return {
// //       'userName': userName,
// //       'userEmail': userEmail,
// //       'isAdult': isAdult,
// //       'isParent': isParent,
// //       'relatedAccountKey': relatedAccountKey,
// //     };
// //   }
// //   Future<UserInfo?> getRelatedUser(Box<UserInfo> box) async {
// //     final key = relatedAccountKey;
// //     if (key == null) return null;
// //     return box.get(key);
// //   }
// }
