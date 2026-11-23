import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

Future<void> setUpCacheModule() async {
  getIt.registerSingletonAsync<SharedPreferences>(() => SharedPreferences.getInstance());
}
