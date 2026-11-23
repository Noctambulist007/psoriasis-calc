import 'package:shared_preferences/shared_preferences.dart';
import 'package:app/data/repository/source/local/settings_local_data_source.dart';

class SettingsLocalDataSourceImpl extends SettingsLocalDataSource {
  final SharedPreferences _sharedPref;
  static const _onboardingKey = 'is_onboarding_completed';

  SettingsLocalDataSourceImpl({required SharedPreferences sharedPref})
      : _sharedPref = sharedPref;

  @override
  bool isOnboardingCompleted() => _sharedPref.getBool(_onboardingKey) ?? false;

  @override
  Future<void> setOnboardingCompleted(bool completed) async =>
      _sharedPref.setBool(_onboardingKey, completed);
}
