import 'package:flutter/material.dart';
import 'package:flutter_application_1/configs/routes.dart';
import 'package:flutter_application_1/controllers/auth_controller.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AuthController.restoreSession();
  runApp(const CarHireApplication());
}

class CarHireApplication extends StatelessWidget {
  const CarHireApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AuthController.isSignedIn ? "/home" : "/",
      getPages: myRoutes,
    );
  }
}
