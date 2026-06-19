import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/create_request_screen.dart';
import 'screens/request_detail_screen.dart';
import 'screens/review_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (ctx) => AuthProvider(),
      child: MaterialApp(
        title: 'Uber Ménage',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/login',
        routes: {
          '/login': (ctx) => LoginScreen(),
          '/register': (ctx) => RegisterScreen(),
          '/home': (ctx) => HomeScreen(),
          '/create': (ctx) => CreateRequestScreen(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/detail') {
            final args = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => RequestDetailScreen(requestId: args),
            );
          }
          if (settings.name == '/review') {
            final args = settings.arguments as int;
            return MaterialPageRoute(
              builder: (_) => ReviewScreen(requestId: args),
            );
          }
          return null;
        },
      ),
    );
  }
}