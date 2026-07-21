import 'dart:async';
import 'package:spazasure/auth/controller/auth_notifier.dart';
import 'package:spazasure/home/controller/chatbot_notifier.dart';
import 'package:spazasure/home/controller/map_notifier.dart';
import 'package:spazasure/home/repository/map_repo.dart';
import 'package:spazasure/models/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart' as gl;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:spazasure/home/widgets/styled_place_search_field.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mp;
import 'package:routemaster/routemaster.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  mp.MapboxMap? mapboxMapController;
  StreamSubscription? _userLocationStream;
  mp.PointAnnotationManager? _pointAnnotationManager;
  mp.CircleAnnotationManager? _circleAnnotationManager;
  bool _storesLoaded = false;
  Store? selectedStore;

  bool _isSearchMode = false;
  double _sheetExtent = 0.45;
  Timer? _debounce;
  final DraggableScrollableController _sheetController =
      DraggableScrollableController();
  final String mapboxAccessToken = dotenv.env['MAPBOX_ACCESS_TOKEN'] ?? '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.listenManual(storesStreamProvider, (_, next) {
        next.whenData((stores) {
          ref.read(mapNotifierProvider.notifier).stores = stores;
          _redrawMarkers(stores);
        });
      });
    });
  }

  @override
  void dispose() {
    _userLocationStream?.cancel();
    _sheetController.dispose();

    // Dispose Mapbox resources
    mapboxMapController?.location.updateSettings(
      mp.LocationComponentSettings(enabled: false),
    );
    mapboxMapController?.dispose();

    super.dispose();
  }

  void _onMapCreated(mp.MapboxMap controller) async {
    mapboxMapController = controller;
    await _setupLocation();

    mapboxMapController?.location.updateSettings(
      mp.LocationComponentSettings(enabled: true, pulsingEnabled: true),
    );

    _circleAnnotationManager =
        await controller.annotations.createCircleAnnotationManager();
    _circleAnnotationManager!.addOnCircleAnnotationClickListener(
      CircleClickListener(_onCircleTapped),
    );

    // Draw initial markers from whatever the stream already has
    final initial = ref.read(storesStreamProvider).valueOrNull;
    if (initial != null) {
      ref.read(mapNotifierProvider.notifier).stores = initial;
      await _redrawMarkers(initial);
    }
  }

  Future<void> _redrawMarkers(List<Store> stores) async {
    final manager = _circleAnnotationManager;
    if (manager == null) return;
    await manager.deleteAll();
    for (final store in stores) {
      try {
        final coords = store.coordinates.split(',');
        if (coords.length != 2) continue;
        final lng = double.parse(coords[0].trim());
        final lat = double.parse(coords[1].trim());
        await manager.create(mp.CircleAnnotationOptions(
          geometry: mp.Point(coordinates: mp.Position(lng, lat)),
          circleRadius: 15.0,
          circleColor: 0xFF00FF00,
          circleOpacity: 0.8,
        ));
      } catch (_) {
        continue;
      }
    }
  }

  void _onCircleTapped(mp.CircleAnnotation annotation) {
    final lat = annotation.geometry.coordinates.lat.toString();
    final lng = annotation.geometry.coordinates.lng.toString();
    final coordinates = '$lng,$lat';
    final stores = ref.read(mapNotifierProvider.notifier).stores;
    final matches = stores
        .where((store) => store.coordinates.trim() == coordinates.trim())
        .toList();
    if (matches.isEmpty) return;
    final matchedStore = matches.first;
    ref.read(selectedStoreProvider.notifier).update((state) => matchedStore);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.only(
            left: 30.0,
            right: 30.0,
            bottom: 160.0,
          ),
          child: Container(
            width: 370,
            height: 290,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      height: 80.0,
                      width: 80.0,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      child: Icon(
                        Icons.store,
                        size: 50,
                        color: const Color.fromARGB(255, 65, 65, 65),
                      ),
                    ),

                    Text(
                      ref.watch(selectedStoreProvider)?.business_name ?? '',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(
                    'Location â€¢ ${ref.watch(selectedStoreProvider)?.business_address ?? ''}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            navigateToStore(context);
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                const Color.fromARGB(255, 65, 65, 65),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          child: const Text(
                            'View Store',
                            style: TextStyle(fontSize: 15, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: ElevatedButton(
                          onPressed: () {
                            final store = ref.read(selectedStoreProvider);
                            if (store == null) return;
                            Navigator.pop(context);
                            final name =
                                Uri.encodeComponent(store.business_name);
                            Routemaster.of(context).push(
                                '/report-store?storeUid=${store.uid}&storeName=$name');
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                          ),
                          child: const Text(
                            'Report Store',
                            style: TextStyle(fontSize: 15, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _setupLocation() async {
    bool serviceEnabled;
    gl.LocationPermission permission;

    serviceEnabled = await gl.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    permission = await gl.Geolocator.checkPermission();
    if (permission == gl.LocationPermission.denied) {
      permission = await gl.Geolocator.requestPermission();
      if (permission == gl.LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == gl.LocationPermission.deniedForever) {
      return Future.error(
        'Location permissions are permanently denied, we cannot request permissions.',
      );
    }

    // Track last update time & position
    DateTime? lastUpdate;
    gl.Position? lastPosition;

    gl.LocationSettings locationSettings = gl.LocationSettings(
      accuracy: gl.LocationAccuracy.high,
      distanceFilter: 10, // only trigger if moved > 10m
    );

    _userLocationStream?.cancel();
    _userLocationStream =
        gl.Geolocator.getPositionStream(
          locationSettings: locationSettings,
        ).listen((gl.Position? position) {
          if (position == null || mapboxMapController == null) return;

          // Throttle to once every 1.5 seconds
          if (lastUpdate != null &&
              DateTime.now().difference(lastUpdate!) <
                  Duration(milliseconds: 1500)) {
            return;
          }

          // Avoid small jitter movements
          if (lastPosition != null) {
            final movedDistance = gl.Geolocator.distanceBetween(
              lastPosition!.latitude,
              lastPosition!.longitude,
              position.latitude,
              position.longitude,
            );
            if (movedDistance < 5) return; // ignore tiny movements
          }

          lastUpdate = DateTime.now();
          lastPosition = position;

          mapboxMapController?.setCamera(
            mp.CameraOptions(
              zoom: 15.0,
              center: mp.Point(
                coordinates: mp.Position(position.longitude, position.latitude),
              ),
            ),
          );
        });
  }

  void navigateToScanner(BuildContext context) {
    Routemaster.of(context).push("/scanner");
  }

  void navigateToStore(BuildContext context) {
    Routemaster.of(context).push("/view_store");
  }

  void navigateToScanned(BuildContext context) {
    Routemaster.of(context).push('/scanner/previously_scanned');
  }

  void navigateToProfile(BuildContext context) {
    Routemaster.of(context).push('/profile');
  }

  void navigateToAddProduct(BuildContext context) {
    Routemaster.of(context).push('/store-home');
  }

  void navigateToChatbot(BuildContext context) {
    Routemaster.of(context).push('/chatbot');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(backgroundColor: Colors.grey, radius: 30),
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          ref.watch(userProvider)?.fullName ?? 'Guest User',
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          ref.watch(userProvider)?.email ?? 'No account signed in',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            ListTile(
              leading: Icon(Icons.edit),
              title: Text('Edit Profile'),
              onTap: () {
                navigateToProfile(context);
              },
            ),

            ListTile(
              leading: Icon(Icons.history),
              title: Text('Previously Scanned'),
              onTap: () {
                navigateToScanned(context);
              },
            ),
            ListTile(
              leading: Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () => Routemaster.of(context).push('/settings'),
            ),
            ListTile(
              leading: Icon(Icons.store_mall_directory),
              title: Text('Switch to store'),
              onTap: () {
                navigateToAddProduct(context);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Log out',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
              ),
              onTap: () async {
                Navigator.pop(context); // close drawer
                await ref
                    .read(authControllerProvider.notifier)
                    .signOut();
              },
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          mp.MapWidget(
            onMapCreated: _onMapCreated,
            styleUri: mp.MapboxStyles.STANDARD,
          ),

          _buildBottomSheet(context),

          // Toolbar that fades in when sheet approaches full screen
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              ignoring: _sheetExtent <= 0.85,
              child: AnimatedOpacity(
                opacity: _sheetExtent > 0.85 ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 150),
                child: Container(
                  color: Colors.white,
                  child: SafeArea(
                    child: SizedBox(
                      height: 56,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.menu),
                              onPressed: () {
                                _scaffoldKey.currentState?.openDrawer();
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.map_outlined),
                              onPressed: () {
                                setState(() => _isSearchMode = false);
                                _sheetController.animateTo(
                                  0.12,
                                  duration: const Duration(milliseconds: 350),
                                  curve: Curves.fastOutSlowIn,
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            child: Builder(builder: (context) {
              final double avatarOpacity = (1.0 -
                      ((_sheetExtent - 0.45) / 0.04).clamp(0.0, 1.0))
                  .clamp(0.0, 1.0);
              return IgnorePointer(
                ignoring: avatarOpacity < 0.05 || _sheetExtent > 0.85,
                child: Opacity(
                  opacity: avatarOpacity,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white,
                        child: IconButton(
                          icon: const Icon(Icons.person, color: Colors.black, size: 20),
                          onPressed: () {
                            _scaffoldKey.currentState?.openDrawer();
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  _buildBottomSheet(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.45,
      minChildSize: 0.12,
      maxChildSize: 1.0,
      snap: true,
      snapSizes: const [0.45, 1.0],
      builder: (context, scrollController) {
        return NotificationListener<DraggableScrollableNotification>(
          onNotification: (notification) {
            setState(() {
              _sheetExtent = notification.extent;

              if (!_isSearchMode && notification.extent >= 0.95) {
                _isSearchMode = true;
              }
              if (_isSearchMode && notification.extent < 0.5) {
                _isSearchMode = false;
              }
            });
            return true;
          },
          child: Builder(builder: (context) {
            final double radius = 20.0 *
                (1.0 - ((_sheetExtent - 0.45) / 0.55).clamp(0.0, 1.0));
            final borderRadius =
                BorderRadius.vertical(top: Radius.circular(radius));
            return ClipRRect(
            borderRadius: borderRadius,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: borderRadius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: ListView(
                      controller: scrollController,
                      children: [
                        // Top spacer â€” starts growing immediately from 0.45
                        SizedBox(
                          height: ((_sheetExtent - 0.45) / 0.55)
                                  .clamp(0.0, 1.0) *
                              80,
                        ),
                        // Drag handle â€” starts fading immediately from 0.45
                        Opacity(
                          opacity: (1.0 -
                                  ((_sheetExtent - 0.45) / 0.03)
                                      .clamp(0.0, 1.0)),
                          child: Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              margin:
                                  const EdgeInsets.only(top: 12, bottom: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFD0D0D0),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                        // Crossfading bar: "Search stores" â†” "Browse registered stores"
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          child: SizedBox(
                            height: 48,
                            child: Stack(
                              children: [
                                // "Browse registered stores" â€” fades IN from 0.45
                                Opacity(
                                  opacity: ((_sheetExtent - 0.45) / 0.05)
                                      .clamp(0.0, 1.0),
                                  child: IgnorePointer(
                                    ignoring: _sheetExtent < 0.47,
                                    child: Container(
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0F0F0),
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14),
                                      child: const Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Browse registered stores',
                                              style: TextStyle(
                                                color: Colors.black87,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                          Icon(Icons.storefront_outlined,
                                              color: Colors.grey),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                // "Search stores" â€” fades OUT from 0.45
                                Opacity(
                                  opacity: (1.0 -
                                          ((_sheetExtent - 0.45) / 0.04)
                                              .clamp(0.0, 1.0)),
                                  child: IgnorePointer(
                                    ignoring: _sheetExtent > 0.47,
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(
                                            () => _isSearchMode = true);
                                        _sheetController.animateTo(
                                          1.0,
                                          duration: const Duration(
                                              milliseconds: 380),
                                          curve: Curves.fastOutSlowIn,
                                        );
                                      },
                                      child: Container(
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF0F0F0),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14),
                                        child: const Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                'Search stores',
                                                style: TextStyle(
                                                    color: Colors.grey),
                                              ),
                                            ),
                                            Icon(Icons.search,
                                                color: Colors.grey),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        // Action buttons â€” always visible
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildSquareContainer(
                                  icon: Icons.barcode_reader,
                                  text: 'Scan Barcode',
                                  onPressed: () =>
                                      navigateToScanner(context),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildSquareContainer(
                                  icon: Icons.comment,
                                  text: 'Lodge complaint',
                                  onPressed: () {
                                    ref
                                        .read(complaintFormProvider)
                                        .reset();
                                    navigateToChatbot(context);
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildSquareContainer(
                                  icon: Icons.data_usage,
                                  text: 'Queries progress',
                                  onPressed: () => Routemaster.of(context)
                                      .push('/my-queries'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // StyledPlaceSearchField â€” fades IN as sheet rises
                        Opacity(
                          opacity: ((_sheetExtent - 0.45) / 0.06)
                              .clamp(0.0, 1.0),
                          child: IgnorePointer(
                            ignoring: _sheetExtent < 0.47,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16),
                              child: StyledPlaceSearchField(
                                accessToken: mapboxAccessToken,
                                hintText: 'Search stores or places',
                                maxResults: 5,
                                searchStores: (query) => ref
                                    .read(mapRepositoryProvider)
                                    .searchByName(query),
                                onPlaceSelected: (place) {
                                  final lat = place.latitude;
                                  final lng = place.longitude;
                                  if (lat == null || lng == null) return;
                                  mapboxMapController?.flyTo(
                                    mp.CameraOptions(
                                      center: mp.Point(
                                        coordinates:
                                            mp.Position(lng, lat),
                                      ),
                                      zoom: 15.0,
                                    ),
                                    mp.MapAnimationOptions(
                                        duration: 1200, startDelay: 0),
                                  );
                                  setState(() => _isSearchMode = false);
                                  _sheetController.animateTo(
                                    0.12,
                                    duration:
                                        const Duration(milliseconds: 400),
                                    curve: Curves.easeOut,
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 300),
                      ],
                  ),     // close ListView
            ),
          );
        }),
        );
      },
    );
  }

  Widget _buildSquareContainer({
    required IconData icon,
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(icon, color: Colors.black, size: 40),
            onPressed: onPressed,
            tooltip: text,
          ),
          Text(
            text,
            style: const TextStyle(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class CircleClickListener extends mp.OnCircleAnnotationClickListener {
  final void Function(mp.CircleAnnotation) onTap;

  CircleClickListener(this.onTap);

  @override
  void onCircleAnnotationClick(mp.CircleAnnotation annotation) {
    onTap(annotation);
  }
}
