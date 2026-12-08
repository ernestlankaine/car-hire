import 'package:flutter_application_1/views/home.dart';
import 'package:flutter_application_1/views/login.dart';
import 'package:flutter_application_1/views/registration.dart';
import 'package:get/get_navigation/src/routes/get_route.dart';

var myRoutes = [
  GetPage(name: "/", page: () => const LoginScreen()),
  GetPage(name: "/registration", page: () => const RegistrationScreen()),
  GetPage(name: "/home", page: () => const HomeScreen()),
  GetPage(name: "/homescreen", page: () => const HomeScreen()),
];
