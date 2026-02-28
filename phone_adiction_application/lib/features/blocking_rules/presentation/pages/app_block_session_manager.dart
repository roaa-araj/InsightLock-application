class AppBlockSessionManager {
  final Map<String, bool> _unlockedApps = {};

  void setUnlocked(String packageName) {
    _unlockedApps[packageName] = true;
  }

  bool isUnlocked(String packageName) {
    return _unlockedApps[packageName] == true;
  }

  void reset(String packageName) {
    _unlockedApps.remove(packageName);
  }

  void resetAll() {
    _unlockedApps.clear();
  }
}
