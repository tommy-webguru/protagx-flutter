import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'external_support_notifier.dart';
import 'store.dart';
import 'account.dart';
import 'draft.dart';
import 'history.dart';
import 'main_page.dart';
import 'page_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.white,
    systemNavigationBarColor: Colors.white,
  ));

  await Hive.initFlutter(); // Web compatible with IndexedDB

  await Hive.openBox<Uint8List>('tileCache');

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<Account>(create: (_) => Account()),
        ChangeNotifierProvider<Store>(create: (_) => Store()..initStore()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _linkSubscription;
  // This future is used to signal the completion of initial link processing.
  late Future<String?> _initialFragmentFuture;
  // This variable is used for stream updates after the FutureBuilder is finished.
  String? fragment;

  @override
  void initState() {
    super.initState();
    _initialFragmentFuture = _initializeFragmentAndSetupLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  // This method now returns a Future containing the initial fragment (or null).
  Future<String?> _initializeFragmentAndSetupLinks() async {
    String? initialFragmentValue;
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null && initialUri.hasFragment) {
        initialFragmentValue = initialUri.fragment.replaceAll('/', '');
        debugPrint('############ initialAppLink: $initialFragmentValue');
      }
    } catch (e) {
      debugPrint('Error getting initial link: $e');
    }

    // Set up the stream for future links.
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      debugPrint('############ onAppLink from stream: ${uri.fragment.replaceAll('/', '')}');
      if (mounted) {
        setState(() {
          // Update 'this.fragment' for subsequent builds that no longer depend on the FutureBuilder if the link changes
          // while the app is running.
          fragment = uri.fragment.replaceAll('/', '');
        });
      }
    }, onError: (err) {
      debugPrint('Error in uriLinkStream: $err');
    });

    // Set `this.fragment` here as well so that the `FutureBuilder` and
    // subsequent stream updates are consistent.
    // If `initialFragmentValue` is set here, `this.fragment` will have
    // the correct initial value for the FutureBuilder's `else` block,
    // if a stream event arrives before the FutureBuilder first builds with `snapshot.data`.
    if (mounted && initialFragmentValue != null) {
      setState(() {
        fragment = initialFragmentValue;
      });
    }

    // This fragment is passed to the FutureBuilder
    return initialFragmentValue;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('de', 'DE'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [
        Locale('en', 'GB'),
        Locale('en', 'US'),
        Locale('de', 'DE'),
      ],
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<Draft>(create: (_) => Draft()),
          ChangeNotifierProvider<History>(create: (_) => History()),
          ChangeNotifierProvider(create: (_) => PageProvider()),
          ChangeNotifierProvider<ExternalSupportNotifier>(create: (_) => ExternalSupportNotifier()),
        ],
        child: FutureBuilder<String?>(
          future: _initialFragmentFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            } else if (snapshot.hasError) {
              return Scaffold(
                body: Center(child: Text('Fehler beim Laden des Links: ${snapshot.error}')),
              );
            } else {
              // The initial link was processed (or there was none)
              // Use snapshot.data as the initial fragment.
              // For subsequent updates from the stream, we use the state's `fragment` variable.
              final currentFragment = fragment ?? snapshot.data;
              debugPrint('########## MainPage fragment (from FutureBuilder/State): $currentFragment');
              return MainPage(fragment: currentFragment);
            }
          },
        ),
      ),
    );
  }
}