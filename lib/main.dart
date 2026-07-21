import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/common/snackbar.dart';
import 'package:spazasure/router.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:routemaster/routemaster.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, Supabase, User;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
  );
  MapboxOptions.setAccessToken(dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '');
  runApp(
    ProviderScope(
      child: Builder(
        builder: (context) {
          return const MyApp();
        },
      ),
    ),
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  String? _lastFetchedUid;

  void getUserData(WidgetRef ref, User data) async {
    if (_lastFetchedUid == data.id) return;
    _lastFetchedUid = data.id;
    final userModel = await ref
        .read(authControllerProvider.notifier)
        .getUser(data.id)
        .first;
    if (mounted) {
      ref.read(userProvider.notifier).update((state) => userModel);
    }
  }

  @override
  Widget build(BuildContext context) {
    final display = ref.watch(authStateChangeProvider);

    return display.when(
      data: (data) {
        return MaterialApp.router(
          debugShowCheckedModeBanner: false,
          title: "SpazaSure",
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.white),
            scaffoldBackgroundColor: Colors.white,
          ),
          routerDelegate: RoutemasterDelegate(
            routesBuilder: (context) {
              if (data != null) {
                getUserData(ref, data);
                return loggedInRoute;
              }
              // Reset tracker on sign out so next login fetches fresh data
              _lastFetchedUid = null;
              return loggedOutRoute;
            },
          ),
          routeInformationParser: const RoutemasterParser(),
        );
      },
      error: (error, stackTrace) => MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text('Error: $error', textDirection: TextDirection.ltr),
          ),
        ),
      ),
      loading: () => const Loader(),
    );
  }
}
