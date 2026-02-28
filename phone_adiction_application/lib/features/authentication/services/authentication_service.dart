import 'package:get/get.dart';
import '../../../models/user_models.dart';
import 'auth_service.dart';

/// Authentication service bridge for blocking system integration
/// This service provides the specific interface needed by the blocking system
/// while leveraging the existing AuthService implementation
class AuthenticationService extends GetxService {
  late final AuthService _authService;

  @override
  void onInit() {
    super.onInit();
    _authService = Get.find<AuthService>();
  }

  /// Get the current authenticated user
  Rx<AppUser?> get currentUser => _authService.currentUser;

  /// Get the current user session
  Rx<UserSession?> get currentSession => _authService.currentSession;

  /// Check if a user is currently logged in
  bool get isLoggedIn => _authService.isLoggedIn;

  /// Check if current user is a parent
//  bool get isParent => _authService.isParent;

  /// Check if current user is a child
  bool get isChild => _authService.isChild;

  /// Check if current user is a normal user
  bool get isPersonalUser => currentUser.value?.userType == UserType.personal;

  /// Check if current user is an adult (18+)
  //bool get isAdult => _authService.isAdult;

  /// Check if current user can modify blocking settings
  /// Only parents and normal users can modify blocking rules
  // bool get canModifyBlocking {
  //   final user = currentUser.value;
  //   if (user == null) return false;
  //
  //   return user.userType == user.userType == UserType.personal;
  // }

  /// Check if current user can unblock apps
  /// Same permissions as modifying blocking
  //bool get canUnblockApps => canModifyBlocking;

  /// Check if current user can block apps manually
  /// Same permissions as modifying blocking
 // bool get canBlockAppsManually => canModifyBlocking;

  /// Check if current user can create/edit/delete rules
  /// Same permissions as modifying blocking
  //bool get canManageRules => canModifyBlocking;

  /// Check if current user can override AI-generated rules
  /// Only parents can override AI rules
  // bool get canOverrideAiRules {
  //   final user = currentUser.value;
  //   return user?.userType == UserType.parent;
  // }

  /// Get user by ID
  AppUser? getUserById(String userId) {
    return _authService.getUserById(userId);
  }

  /// Get all users
  List<AppUser> getAllUsers() {
    return _authService.getAllUsers();
  }

  /// Get child users for a parent
  // List<AppUser> getChildUsers() {
  //   final user = currentUser.value;
  //   if (user?.userType == UserType.parent && user?.generatedUUID != null) {
  //     return _authService.getChildUsersByParentUuid(user!.generatedUUID!);
  //   }
  //   return [];
  // }

  /// Get parent user for current child
  // AppUser? getParentUser() {
  //   final user = currentUser.value;
  //   if (user?.userType == UserType.child && user?.id != null) {
  //     return _authService.getParentByChildUuid(user!.id);
  //   }
  //   return null;
  // }

  /// Check if a specific user can modify blocking for another user
  // bool canUserModifyBlockingFor(String targetUserId, [AppUser? currentUserOverride]) {
  //   final currentUserToCheck = currentUserOverride ?? currentUser.value;
  //   if (currentUserToCheck == null) return false;
  //
  //   // Users can always modify their own blocking (if they have permission)
  //   if (currentUserToCheck.id == targetUserId) {
  //     return currentUserToCheck.userType == UserType.parent ||
  //            currentUserToCheck.userType == UserType.normal;
  //   }
  //
  //   // Parents can modify blocking for their children
  //   if (currentUserToCheck.userType == UserType.parent) {
  //     final targetUser = getUserById(targetUserId);
  //     if (targetUser != null &&
  //         targetUser.userType == UserType.child &&
  //         targetUser.parentUUID == currentUserToCheck.generatedUUID) {
  //       return true;
  //     }
  //   }
  //
  //   return false;
  // }

  /// Check if current user is a child of a specific parent
  // bool isChildOf(String parentUserId) {
  //   final user = currentUser.value;
  //   if (user?.userType != UserType.child) return false;
  //
  //   final parent = getUserById(parentUserId);
  //   return parent?.generatedUUID == user?.parentUUID;
  // }

  /// Get user type display name
  String getUserTypeDisplayName([AppUser? user]) {
    final userToCheck = user ?? currentUser.value;
    switch (userToCheck?.userType) {
      case UserType.child:
        return 'Child';
      case UserType.personal:
        return 'Normal User';
      default:
        return 'Unknown';
    }
  }

  /// Get user's age
  int? getUserAge([AppUser? user]) {
    final userToCheck = user ?? currentUser.value;
    if (userToCheck == null) return null;

    final today = DateTime.now();
    final birthDate = userToCheck.dateOfBirth;
    int age = today.year - birthDate.year;
    
    if (today.month < birthDate.month ||
        (today.month == birthDate.month && today.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }

  /// Check if user is a minor (under 18)
  bool isMinor([AppUser? user]) {
    final age = getUserAge(user);
    return age != null && age < 18;
  }

  /// Register a new user (delegates to AuthService)
  Future<AppUser> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required DateTime dateOfBirth,
    required UserType userType,
    required String pin,
    String? parentUUID,
  }) async {
    return await _authService.registerUser(
      firstName: firstName,
      lastName: lastName,
      email: email,
      dateOfBirth: dateOfBirth,
      userType: userType,
      pinHash: pin,
     // parentUUID: parentUUID,
    );
  }

  /// Login user (delegates to AuthService)
  Future<AppUser> loginUser(String userId) async {
    return await _authService.loginUser(userId);
  }

  /// Logout current user (delegates to AuthService)
  Future<void> logout() async {
    await _authService.logout();
  }

  /// Update user information (delegates to AuthService)
  Future<void> updateUser(AppUser updatedUser) async {
    await _authService.updateUser(updatedUser);
  }

  /// Delete/deactivate user (delegates to AuthService)
  Future<void> deleteUser(String userId) async {
    await _authService.deleteUser(userId);
  }

  /// Get parent UUID for sharing (delegates to AuthService)
  // String? getParentUUIDForSharing() {
  //   return _authService.getParentUUIDForSharing();
  // }

  /// Validate if a user has permission to perform a blocking action
  /// This is a comprehensive permission check used by the blocking service
  // bool validateBlockingPermission({
  //   required BlockingAction action,
  //   String? targetUserId,
  //   AppUser? currentUserOverride,
  // }) {
  //   final user = currentUserOverride ?? currentUser.value;
  //   if (user == null) return false;
  //
  //   switch (action) {
  //     case BlockingAction.manualBlock:
  //     case BlockingAction.manualUnblock:
  //       if (targetUserId != null) {
  //         return canUserModifyBlockingFor(targetUserId, user);
  //       }
  //       return canModifyBlocking;
  //
  //     case BlockingAction.createRule:
  //     case BlockingAction.updateRule:
  //     case BlockingAction.deleteRule:
  //       return canManageRules;
  //
  //     case BlockingAction.overrideAiRule:
  //       return canOverrideAiRules;
  //
  //     case BlockingAction.enableBlocking:
  //     case BlockingAction.disableBlocking:
  //       return canModifyBlocking;
  //
  //     case BlockingAction.viewBlockedApps:
  //       return true; // Anyone can view their own blocked apps
  //
  //     case BlockingAction.clearAllRules:
  //       return user.userType == UserType.parent; // Only parents can clear all rules
  //   }
  // }

  /// Log authentication events (for audit purposes)
  void logAuthEvent(String event, {Map<String, dynamic>? details}) {
    final user = currentUser.value;
    print('[AUTH] $event - User: ${user?.id} (${user?.userType}) - Details: $details');
  }
}

/// Enum for different blocking actions that require permission validation
enum BlockingAction {
  manualBlock,
  manualUnblock,
  createRule,
  updateRule,
  deleteRule,
  overrideAiRule,
  enableBlocking,
  disableBlocking,
  viewBlockedApps,
  clearAllRules,
}