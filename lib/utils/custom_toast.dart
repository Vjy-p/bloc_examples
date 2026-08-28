import 'package:flutter_easyloading/flutter_easyloading.dart';

Future customToast({required String text}) async {
  await EasyLoading.showToast(text);
}
