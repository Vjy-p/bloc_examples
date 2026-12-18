import 'package:shared_preferences/shared_preferences.dart';

class AddressServices {
  Future<List<String>> getAddress() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> address = prefs.getStringList('address') ?? [];
    return address;
  }

  Future<void> setAddress({required List<String> address}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('address', address);
  }
}
