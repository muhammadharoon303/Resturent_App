import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/restaurant_repository.dart';
import 'data/repositories/order_repository.dart';
import 'data/repositories/location_repository.dart';
import 'data/services/firebase_service.dart';
import 'data/services/firebase_auth_service.dart';
import 'ui/view_models/app_role_view_model.dart';
import 'ui/view_models/cart_view_model.dart';
import 'ui/core/theme.dart';
import 'ui/features/auth/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseService().initializeFirebase();
  runApp(const FoodDeliveryApp());
}

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (_) => FirebaseAuthService()),
        ChangeNotifierProvider(create: (_) => AppRoleViewModel()),
        ChangeNotifierProvider(create: (_) => LocationRepository()),
        ChangeNotifierProvider(create: (_) => RestaurantRepository()),
        ChangeNotifierProvider(create: (_) => OrderRepository()),
        ChangeNotifierProvider(create: (_) => CartViewModel()),
      ],
      child: MaterialApp(
        title: 'QuickGo Delivery',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const SplashScreen(),
      ),
    );
  }
}
