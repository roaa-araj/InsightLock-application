import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';

part 'parental_service.g.dart';

@HiveType(typeId: 3)
class ChildProfile {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final DateTime dateOfBirth;

  @HiveField(3)
  final String? profilePicture;

  @HiveField(4)
  final List<String> restrictedApps;

  @HiveField(5)
  final Map<String, Duration> appLimits;

  @HiveField(6)
  final Duration dailyScreenTimeLimit;

  @HiveField(7)
  final List<String> allowedTimes; // JSON encoded time ranges

  const ChildProfile({
    required this.id,
    required this.name,
    required this.dateOfBirth,
    this.profilePicture,
    this.restrictedApps = const [],
    this.appLimits = const {},
    this.dailyScreenTimeLimit = const Duration(hours: 2),
    this.allowedTimes = const [],
  });

  int get age => DateTime.now().year - dateOfBirth.year;

  factory ChildProfile.fromMap(Map<String, dynamic> map) {
    return ChildProfile(
      id: map['id'] as String,
      name: map['name'] as String,
      dateOfBirth: DateTime.parse(map['dateOfBirth'] as String),
      profilePicture: map['profilePicture'] as String?,
      restrictedApps: List<String>.from(map['restrictedApps'] as List),
      appLimits: Map<String, Duration>.from(
        (map['appLimits'] as Map).map(
          (key, value) => MapEntry(key, Duration(milliseconds: value as int)),
        ),
      ),
      dailyScreenTimeLimit: Duration(milliseconds: map['dailyScreenTimeLimit'] as int),
      allowedTimes: List<String>.from(map['allowedTimes'] as List),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'profilePicture': profilePicture,
      'restrictedApps': restrictedApps,
      'appLimits': appLimits.map((key, value) => MapEntry(key, value.inMilliseconds)),
      'dailyScreenTimeLimit': dailyScreenTimeLimit.inMilliseconds,
      'allowedTimes': allowedTimes,
    };
  }
}

class ParentalService extends GetxService {
  final RxList<ChildProfile> _children = <ChildProfile>[].obs;
  final RxBool _parentalModeEnabled = false.obs;

  List<ChildProfile> get children => _children;
  bool get parentalModeEnabled => _parentalModeEnabled.value;

  @override
  void onInit() {
    super.onInit();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    // Load children from storage
    // For now, add a mock child
    _children.add(ChildProfile(
      id: '1',
      name: 'Alex',
      dateOfBirth: DateTime(2010, 5, 15),
      dailyScreenTimeLimit: const Duration(hours: 2),
    ));
  }

  Future<void> addChild(ChildProfile child) async {
    _children.add(child);
    // TODO: Save to storage
  }

  Future<void> updateChild(String childId, ChildProfile updatedChild) async {
    final index = _children.indexWhere((child) => child.id == childId);
    if (index != -1) {
      _children[index] = updatedChild;
      // TODO: Save to storage
    }
  }

  Future<void> removeChild(String childId) async {
    _children.removeWhere((child) => child.id == childId);
    // TODO: Save to storage
  }

  Future<void> setAppLimit(String childId, String packageName, Duration limit) async {
    final childIndex = _children.indexWhere((child) => child.id == childId);
    if (childIndex != -1) {
      final child = _children[childIndex];
      final updatedLimits = Map<String, Duration>.from(child.appLimits);
      updatedLimits[packageName] = limit;

      final updatedChild = ChildProfile(
        id: child.id,
        name: child.name,
        dateOfBirth: child.dateOfBirth,
        profilePicture: child.profilePicture,
        restrictedApps: child.restrictedApps,
        appLimits: updatedLimits,
        dailyScreenTimeLimit: child.dailyScreenTimeLimit,
        allowedTimes: child.allowedTimes,
      );

      _children[childIndex] = updatedChild;
      // TODO: Save to storage
    }
  }

  Future<void> restrictApp(String childId, String packageName) async {
    final childIndex = _children.indexWhere((child) => child.id == childId);
    if (childIndex != -1) {
      final child = _children[childIndex];
      final updatedRestrictions = List<String>.from(child.restrictedApps);
      if (!updatedRestrictions.contains(packageName)) {
        updatedRestrictions.add(packageName);
      }

      final updatedChild = ChildProfile(
        id: child.id,
        name: child.name,
        dateOfBirth: child.dateOfBirth,
        profilePicture: child.profilePicture,
        restrictedApps: updatedRestrictions,
        appLimits: child.appLimits,
        dailyScreenTimeLimit: child.dailyScreenTimeLimit,
        allowedTimes: child.allowedTimes,
      );

      _children[childIndex] = updatedChild;
      // TODO: Save to storage
    }
  }

  Future<void> unrestrictApp(String childId, String packageName) async {
    final childIndex = _children.indexWhere((child) => child.id == childId);
    if (childIndex != -1) {
      final child = _children[childIndex];
      final updatedRestrictions = List<String>.from(child.restrictedApps);
      updatedRestrictions.remove(packageName);

      final updatedChild = ChildProfile(
        id: child.id,
        name: child.name,
        dateOfBirth: child.dateOfBirth,
        profilePicture: child.profilePicture,
        restrictedApps: updatedRestrictions,
        appLimits: child.appLimits,
        dailyScreenTimeLimit: child.dailyScreenTimeLimit,
        allowedTimes: child.allowedTimes,
      );

      _children[childIndex] = updatedChild;
      // TODO: Save to storage
    }
  }

  Future<Map<String, dynamic>> getChildReport(String childId) async {
    final child = _children.firstWhereOrNull((c) => c.id == childId);
    if (child == null) return {};

    // Mock report data
    return {
      'child': child,
      'weeklyScore': 75,
      'mostUsedApp': 'Instagram',
      'totalScreenTime': const Duration(hours: 14),
      'usageSpike': false,
    };
  }

  Future<List<Map<String, dynamic>>> getChildrenReports() async {
    return await Future.wait(
      _children.map((child) => getChildReport(child.id)),
    );
  }

  void toggleParentalMode() {
    _parentalModeEnabled.value = !_parentalModeEnabled.value;
  }

  bool isAppRestrictedForChild(String childId, String packageName) {
    final child = _children.firstWhereOrNull((c) => c.id == childId);
    return child?.restrictedApps.contains(packageName) ?? false;
  }

  Duration? getAppLimitForChild(String childId, String packageName) {
    final child = _children.firstWhereOrNull((c) => c.id == childId);
    return child?.appLimits[packageName];
  }
}
