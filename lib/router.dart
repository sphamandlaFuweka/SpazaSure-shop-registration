import 'package:spazasure/auth/view/login_screen.dart';
import 'package:spazasure/auth/view/register_screen.dart';
import 'package:spazasure/common/nav.dart';
import 'package:spazasure/home/view/addProduct/addProductScreen.dart';
import 'package:spazasure/home/view/addProduct/editProductScreen.dart';
import 'package:spazasure/home/view/addProduct/viewProductsPage.dart';
import 'package:spazasure/home/view/store/store_home_screen.dart';
import 'package:spazasure/home/view/complaint_view/chatbot_screen.dart';
import 'package:spazasure/home/view/complaint_view/pinpoint_screen.dart';
import 'package:spazasure/home/view/complaint_view/my_queries_screen.dart';
import 'package:spazasure/home/view/complaint_view/report_store_screen.dart';
import 'package:spazasure/home/view/previously_scanned.dart';
import 'package:spazasure/home/view/scanner.dart';
import 'package:spazasure/home/view/view_business_screen.dart';
import 'package:spazasure/profile/profile.dart';
import 'package:spazasure/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:routemaster/routemaster.dart';

final loggedOutRoute = RouteMap(
  onUnknownRoute: (_) => const Redirect('/login'),
  routes: {
    '/': (_) => const Redirect('/login'),
    '/login': (_) => const MaterialPage(child: LoginPage()),
    '/register': (_) => const MaterialPage(child: SignUpPage()),
  },
);

final loggedInRoute = RouteMap(
  onUnknownRoute: (_) => const Redirect('/'),
  routes: {
    '/': (_) => const MaterialPage(child: Nav()),
    '/scanner': (_) => const MaterialPage(child: MobileScannerScreen()),
    '/scanner/previously_scanned': (_) =>
        const MaterialPage(child: ScannedProductsScreen()),
    '/view_store': (_) => const MaterialPage(child: ViewBusinessScreen()),
    '/chatbot': (route) {
      final message = route.queryParameters['msg'] ?? '';
      return MaterialPage(child: ChatbotScreen(initialMessage: message));
    },
    '/pinpoint': (_) =>
        const MaterialPage(child: PinPointStoreLocationScreen()),

    '/profile': (_) => const MaterialPage(child: ProfileScreen()),
      '/add-product': (_) => const MaterialPage(child: AddProductsPage()),
      '/view-product': (_) => const MaterialPage(child: ViewProductsPage()),
      '/edit-product/:id': (route) {
        final id = route.pathParameters['id'] ?? '';
        return MaterialPage(child: EditProductsPage(productID: id));
      },
      '/store-home': (_) => const MaterialPage(child: StoreHomeScreen()),
      '/settings': (_) => const MaterialPage(child: SettingsScreen()),
      '/my-queries': (_) => const MaterialPage(child: MyQueriesScreen()),
      '/report-store': (route) {
        final storeUid = route.queryParameters['storeUid'] ?? '';
        final storeName = route.queryParameters['storeName'] ?? 'Store';
        return MaterialPage(
            child: ReportStoreScreen(storeUid: storeUid, storeName: storeName));
      },
  },
);
