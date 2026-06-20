import 'package:dompetku/pages/home_page.dart';
import 'package:dompetku/pages/splash_page.dart';
import 'package:flutter/material.dart';
import 'route_path.dart';
import '../pages/add_transaction_page.dart';
import '../pages/chart_page.dart';
import '../pages/budget_page.dart';

class RouteBuilder {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutePath.splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case RoutePath.home:
        return MaterialPageRoute(builder: (_) => const HomePage());
      case RoutePath.addTransaction:
        return MaterialPageRoute(builder: (_) => const AddTransactionPage());
      case RoutePath.chart:
        return MaterialPageRoute(builder: (_) => const ChartPage());
      case RoutePath.budget:
        return MaterialPageRoute(builder: (_) => const BudgetPage());
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Rute tidak ditemukan: ${settings.name}')),
          ),
        );
    }
  }
}
