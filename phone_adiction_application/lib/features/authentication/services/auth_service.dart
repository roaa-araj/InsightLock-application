import 'package:get/get.dart';
import 'package:hive_ce/hive.dart';
import 'package:uuid/uuid.dart';
import 'package:collection/collection.dart';
import '../../../models/user_models.dart';

class AuthService extends GetxService {
  static const String _usersBoxName = 'users_box';
  static const String _sessionsBoxName = 'sessions_box';
  static const String _currentUserKey = 'current_user';
  static const String _currentSessionKey = 'current_session';

  late Box<AppUser> _usersBox;
  late Box<UserSession> _sessionsBox;
  late Box _settingsBox;

  final Rx<AppUser?> currentUser = Rx<AppUser?>(null);
  final Rx<UserSession?> currentSession = Rx<UserSession?>(null);
  final _uuid = const Uuid();

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeBoxes();
    await _loadCurrentUser();
  }

  Future<void> _initializeBoxes() async {
    try {
      // Adapters are now registered globally in main.dart
      _usersBox = await Hive.openBox<AppUser>(_usersBoxName);
      _sessionsBox = await Hive.openBox<UserSession>(_sessionsBoxName);
      _settingsBox = await Hive.openBox('settings');
    } catch (e) {
      print('Error initializing authentication boxes: $e');
      rethrow;
    }
  }

  Future<void> _loadCurrentUser() async {
    try {
      final userId = _settingsBox.get(_currentUserKey);
      print('[DEBUG] Loaded userId from settings: $userId');

      if (userId != null) {
        final user = _usersBox.get(userId);
        print('[DEBUG] Fetched user from usersBox: $user');

        if (user != null && user.isActive) {
          currentUser.value = user;
          print('[DEBUG] Current user set: ${currentUser.value?.firstName}');

          // Load current session
          final sessionId = _settingsBox.get(_currentSessionKey);
          print('[DEBUG] Loaded sessionId from settings: $sessionId');

          if (sessionId != null) {
            final session = _sessionsBox.get(sessionId);
            print('[DEBUG] Fetched session from sessionsBox: $session');

            if (session != null) {
              currentSession.value = session;
              print(
                '[DEBUG] Current session set: ${currentSession.value?.sessionId}',
              );
            } else {
              print(
                '[DEBUG] Session not found, creating a new session for user $userId',
              );
              await loginUser(userId);
            }
          } else {
            print(
              '[DEBUG] No sessionId in settings, creating a new session for user $userId',
            );
            await loginUser(userId);
          }
        } else {
          print('[DEBUG] User is null or inactive, cannot set current user');
        }
      } else {
        print('[DEBUG] No userId found in settings, user is not logged in');
      }
    } catch (e, st) {
      print('[ERROR] Error loading current user: $e');
      print(st);
    }
  }

  Future<AppUser> registerUser({
    required String firstName,
    required String lastName,
    required String email,
    required DateTime dateOfBirth,
    required UserType userType,
    String? pinHash,
  }) async {
    try {
      final userId = _uuid.v4();
      final now = DateTime.now();

      String? generatedUUID;
      //if (userType == UserType.parent) {
      generatedUUID = _uuid.v4();
      //  }

      // Validate parent UUID if child account
      // if (userType == UserType.child && parentUUID != null) {
      //   final parentExists = _usersBox.values.any(
      //     (user) =>
      //         user.generatedUUID == parentUUID &&
      //         user.userType == UserType.parent,
      //   );
      //   if (!parentExists) {
      //     throw Exception(
      //       'Invalid parent code. Please check the code and try again.',
      //     );
      //   }
      // }

      final user = AppUser(
        id: userId,
        firstName: firstName,
        lastName: lastName,
        email: email,
        dateOfBirth: dateOfBirth,
        userType: userType,
        generatedUUID: generatedUUID,
        createdAt: now,
        updatedAt: now,
        pinHash: pinHash,
      );

      // Validate adult status for parent accounts
      // if (userType == UserType.parent && !user.isAdult) {
      //   throw Exception('You must be 18 or older to create a parent account.');
      // }

      await _usersBox.put(userId, user);
      return user;
    } catch (e) {
      print('Error registering user: $e');
      rethrow;
    }
  }

  Future<AppUser> loginUser(String userId) async {
    try {
      final user = _usersBox.get(userId);
      if (user == null) {
        throw Exception('User not found');
      }

      if (!user.isActive) {
        throw Exception('User account is disabled');
      }

      // Create new session
      final sessionId = _uuid.v4();
      final session = UserSession(
        userId: userId,
        sessionId: sessionId,
        loginTime: DateTime.now(),
      );

      await _sessionsBox.put(sessionId, session);
      await _settingsBox.put(_currentUserKey, userId);
      await _settingsBox.put(_currentSessionKey, sessionId);

      currentUser.value = user;
      currentSession.value = session;
      //  print('user logged in user ${user.id} ${user.firstName} ${currentUser.value}');
      return user;
    } catch (e) {
      print('Error logging in user: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    try {
      if (currentSession.value != null) {
        final updatedSession = currentSession.value!.copyWith(
          logoutTime: DateTime.now(),
          isActive: false,
        );
        await _sessionsBox.put(currentSession.value!.sessionId, updatedSession);
      }

      await _settingsBox.delete(_currentUserKey);
      await _settingsBox.delete(_currentSessionKey);

      currentUser.value = null;
      currentSession.value = null;
    } catch (e) {
      print('Error logging out: $e');
      rethrow;
    }
  }

  List<AppUser> getAllUsers() {
    return _usersBox.values.where((user) => user.isActive).toList();
  }

  AppUser? getUserById(String userId) {
    return _usersBox.get(userId);
  }

  // List<AppUser> getChildUsersByParentUuid(String parentUUID) {
  //   return _usersBox.values
  //       .where(
  //         (user) =>
  //             user.parentUUID == parentUUID &&
  //             user.userType == UserType.child &&
  //             user.isActive,
  //       )
  //       .toList();
  // }

  // AppUser? getParentByChildUuid(String childId) {
  //   final child = _usersBox.get(childId);
  //   if (child?.parentUUID != null) {
  //     return _usersBox.values.firstWhereOrNull(
  //       (user) => user.generatedUUID == child!.parentUUID,
  //     );
  //   }
  //   return null;
  // }

  bool get isLoggedIn => currentUser.value != null;

  // bool get isParent => currentUser.value?.userType == UserType.parent;

  bool get isChild => currentUser.value?.userType == UserType.child;

  bool get isPersonal => currentUser.value?.userType == UserType.personal;

  Future<void> updateUser(AppUser updatedUser) async {
    try {
      final user = updatedUser.copyWith(updatedAt: DateTime.now());
      await _usersBox.put(user.id, user);

      if (currentUser.value?.id == user.id) {
        currentUser.value = user;
      }
    } catch (e) {
      print('Error updating user: $e');
      rethrow;
    }
  }

  Future<void> deleteUser(String userId) async {
    try {
      final user = _usersBox.get(userId);
      if (user != null) {
        final deactivatedUser = user.copyWith(
          isActive: false,
          updatedAt: DateTime.now(),
        );
        await _usersBox.put(userId, deactivatedUser);
      }
    } catch (e) {
      print('Error deleting user: $e');
      rethrow;
    }
  }

  String? getUUIDForSharing() {
    // if (isParent) {
    return currentUser.value?.generatedUUID;
    //}
    // return null;
  }
}
