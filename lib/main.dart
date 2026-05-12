

import 'package:flutter/material.dart';
import 'package:halamadrid/view/cart/cart_data.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:halamadrid/view/splash_screen.dart';
import 'package:halamadrid/view/Shared_data.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://ovdpqgnwoeivtkqumptk.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im92ZHBxZ253b2VpdnRrcXVtcHRrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzc5NzE3OTYsImV4cCI6MjA5MzU0Nzc5Nn0.7kztVUjQEbh1zaiE25DebaM3yvoVU8xRzUcNGow0yG4',
  );

  await Hive.initFlutter();
  await CartData.init();

  await Hive.openBox('productsBox');
  await Hive.openBox('cartBox');
  await Hive.openBox('usersBox');
  await Hive.openBox('customersBox');
  await Hive.openBox('ordersBox');
  await Hive.openBox('wishlistBox');
  await Hive.openBox('sessionBox');    
  await Hive.openBox('refundsBox');    
  await Hive.openBox('notificationsBox'); 

  await SharedDataService.seedProductsIfEmpty();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        primaryColor: const Color(0xFFD4AF37),
      ),
      home: const SplashScreen(),
    );
  }
}