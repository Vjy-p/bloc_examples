import 'package:flutter_easyloading/flutter_easyloading.dart';

Future customLoading() async {
  await EasyLoading.show();
}

Future stopLoading() async {
  await EasyLoading.dismiss();
}
