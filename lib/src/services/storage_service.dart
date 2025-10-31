// Small helper if we want to extend storage later. Kept minimal for now.
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static Future<SharedPreferences> prefs() async => await SharedPreferences.getInstance();
}
