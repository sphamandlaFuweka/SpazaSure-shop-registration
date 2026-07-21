import 'dart:async';
import 'dart:convert';

import 'package:spazasure/models/store.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mapbox_autocomplete_place_search/mapbox_autocomplete_place_search.dart';

class StyledPlaceSearchField extends StatefulWidget {
  final String accessToken; // kept for API compat, not used for geocoding
  final String hintText;
  final int maxResults;
  final void Function(Place) onPlaceSelected;
  /// Optional: called with (lat, lng) for each result.
  /// Return true â†’ verified (green badge), false â†’ unverified (red badge).
  final Future<bool> Function(double lat, double lng)? verifyLocation;
  /// Optional: search DB stores by name. Results appear at the top with a
  /// green Verified badge; Nominatim results follow with red Unverified.
  final Future<List<Store>> Function(String query)? searchStores;

  const StyledPlaceSearchField({
    super.key,
    required this.accessToken,
    required this.onPlaceSelected,
    this.hintText = 'Search stores',
    this.maxResults = 5,
    this.verifyLocation,
    this.searchStores,
  });

  @override
  State<StyledPlaceSearchField> createState() =>
      _StyledPlaceSearchFieldState();
}

class _StyledPlaceSearchFieldState extends State<StyledPlaceSearchField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  List<_PlaceResult> _results = [];
  Timer? _debounce;
  double _fieldWidth = 300;

  static const _userAgent = 'Authentic8App/1.0';

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) _removeOverlay();
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    _removeOverlay();
    super.dispose();
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showOverlay() {
    _removeOverlay();
    if (_results.isEmpty) return;

    _overlayEntry = OverlayEntry(
      builder: (_) => CompositedTransformFollower(
        link: _layerLink,
        showWhenUnlinked: false,
        offset: const Offset(0, 52),
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: _fieldWidth,
            child: Material(
              color: Colors.transparent,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 260),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  shrinkWrap: true,
                  itemCount: _results.length,
                  itemBuilder: (_, i) {
                    final r = _results[i];
                    if (r.isHeader) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                        child: Text(
                          r.name,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey,
                            letterSpacing: 0.3,
                          ),
                        ),
                      );
                    }
                    return ListTile(
                      dense: true,
                      leading: Icon(
                        r.type == 'store'
                            ? Icons.storefront_outlined
                            : Icons.location_on_outlined,
                        color: r.type == 'store'
                            ? Colors.green.shade600
                            : Colors.grey,
                        size: 18,
                      ),
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(r.name,
                                style: const TextStyle(fontSize: 13)),
                          ),
                          if (r.isVerified != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: r.isVerified!
                                    ? Colors.green.shade50
                                    : Colors.red.shade50,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: r.isVerified!
                                      ? Colors.green.shade400
                                      : Colors.red.shade300,
                                ),
                              ),
                              child: Text(
                                r.isVerified! ? 'Verified' : 'Unverified',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: r.isVerified!
                                      ? Colors.green.shade700
                                      : Colors.red.shade600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      subtitle: Text(r.fullAddress,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      onTap: () => _onSelect(r),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      _results = [];
      _removeOverlay();
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final query = value.trim();

      // Run DB + Nominatim in parallel
      final futures = await Future.wait([
        widget.searchStores != null
            ? widget.searchStores!(query)
            : Future.value(<Store>[]),
        _search(query),
      ]);

      final stores = futures[0] as List<Store>;
      var nominatim = futures[1] as List<_PlaceResult>;

      // Convert DB stores â†’ _PlaceResult (always Verified)
      final dbResults = stores.map((s) {
        final parts = s.coordinates.split(',');
        final lng = double.tryParse(parts[0].trim()) ?? 0.0;
        final lat = double.tryParse(parts[1].trim()) ?? 0.0;
        return _PlaceResult(
          name: s.business_name,
          fullAddress: s.business_address.isNotEmpty
              ? s.business_address
              : s.coordinates,
          lat: lat,
          lng: lng,
          placeId: s.uid,
          type: 'store',
          isVerified: true,
        );
      }).toList();

      // Verify Nominatim results if callback provided
      if (widget.verifyLocation != null && nominatim.isNotEmpty) {
        final flags = await Future.wait(
          nominatim.map((r) => widget.verifyLocation!(r.lat, r.lng)),
        );
        nominatim = [
          for (int i = 0; i < nominatim.length; i++)
            nominatim[i].copyWith(isVerified: flags[i]),
        ];
      } else if (widget.searchStores != null) {
        nominatim =
            nominatim.map((r) => r.copyWith(isVerified: false)).toList();
      }

      // Build final list: DB first, then a header if no DB match, then places
      final List<_PlaceResult> merged = [];
      if (dbResults.isNotEmpty) {
        merged.addAll(dbResults);
        if (nominatim.isNotEmpty) {
          merged.add(_PlaceResult.header('Nearby places'));
          merged.addAll(nominatim);
        }
      } else if (nominatim.isNotEmpty) {
        if (widget.searchStores != null) {
          merged.add(_PlaceResult.header('"$query" not found in registered stores'));
        }
        merged.addAll(nominatim);
      }

      if (mounted) {
        _results = merged;
        _showOverlay();
      }
    });
  }

  Future<List<_PlaceResult>> _search(String query) async {
    try {
      final uri =
          Uri.parse('https://nominatim.openstreetmap.org/search').replace(
        queryParameters: {
          'q': query,
          'format': 'json',
          'limit': widget.maxResults.toString(),
          'addressdetails': '1',
        },
      );
      final response =
          await http.get(uri, headers: {'User-Agent': _userAgent});
      if (response.statusCode != 200) return [];
      final data = jsonDecode(response.body) as List;
      return data.map((f) {
        final name = (f['name'] as String?)?.isNotEmpty == true
            ? f['name'] as String
            : (f['display_name'] as String? ?? '').split(',').first.trim();
        return _PlaceResult(
          name: name,
          fullAddress: f['display_name'] as String? ?? '',
          lat: double.tryParse(f['lat'] as String? ?? '0') ?? 0.0,
          lng: double.tryParse(f['lon'] as String? ?? '0') ?? 0.0,
          placeId: f['place_id']?.toString() ?? '',
          type: f['type'] as String? ?? 'place',
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  void _onSelect(_PlaceResult r) {
    if (r.isHeader) return;
    _controller.text = r.fullAddress;
    _results = [];
    _removeOverlay();
    _focusNode.unfocus();
    final place = Place(
      id: r.placeId,
      type: 'Feature',
      placeType: r.type,
      relevance: 1.0,
      properties: const Properties(),
      text: r.name,
      placeName: r.fullAddress,
      center: [r.lng, r.lat],
      geometry: Geometry(type: 'Point', coordinates: [r.lng, r.lat]),
      context: const [],
      bbox: const [],
    );
    widget.onPlaceSelected(place);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (ctx, constraints) {
        if (constraints.maxWidth.isFinite) {
          _fieldWidth = constraints.maxWidth;
        }
        return CompositedTransformTarget(
          link: _layerLink,
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            onChanged: _onChanged,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF0F0F0),
              hintText: widget.hintText,
              hintStyle: const TextStyle(color: Colors.grey),
              suffixIcon: const Icon(Icons.search, color: Colors.grey),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(12),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(12),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide.none,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PlaceResult {
  final String name;
  final String fullAddress;
  final double lat;
  final double lng;
  final String placeId;
  final String type;
  final bool? isVerified;
  final bool isHeader; // non-tappable separator row

  const _PlaceResult({
    required this.name,
    required this.fullAddress,
    required this.lat,
    required this.lng,
    required this.placeId,
    required this.type,
    this.isVerified,
    this.isHeader = false,
  });

  _PlaceResult copyWith({bool? isVerified}) => _PlaceResult(
        name: name,
        fullAddress: fullAddress,
        lat: lat,
        lng: lng,
        placeId: placeId,
        type: type,
        isVerified: isVerified,
        isHeader: isHeader,
      );

  static _PlaceResult header(String text) => _PlaceResult(
        name: text,
        fullAddress: '',
        lat: 0,
        lng: 0,
        placeId: '',
        type: 'header',
        isHeader: true,
      );
}
