import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:get/get.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:right_routes/core/constants/services/api_client.dart';
import 'package:right_routes/views/home/create_new_routes/confirm_your_routes/create_route_after_confirm_route/after_confirm_controller.dart';
import 'package:right_routes/utils/map_icon_util.dart';

class AfterConfirmMap extends StatefulWidget {
  final bool isFullScreen;
  const AfterConfirmMap({super.key, this.isFullScreen = false});

  @override
  State<AfterConfirmMap> createState() => _AfterConfirmMapState();
}

class _AfterConfirmMapState extends State<AfterConfirmMap> {
  MapLibreMapController? mapController;
  final AfterConfirmController _ctrl = Get.find<AfterConfirmController>();

  Symbol? _startSymbol;
  Symbol? _endSymbol;
  Line? _routeLine;
  Fill? _startGeofenceFill;
  Fill? _endGeofenceFill;
  String _geofenceText = '';
  double _routeDistanceMeters = 0.0;
  int _pickingState = 0; // 0=Start, 1=End, 2=Done

  void _updatePickingState() {
    if (_ctrl.endLat.value.isNotEmpty) {
      _pickingState = 2;
    } else if (_ctrl.startLat.value.isNotEmpty) {
      _pickingState = 1;
    } else {
      _pickingState = 0;
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.isFullScreen ? double.infinity : 300.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4.r),
      ),
      clipBehavior: Clip.hardEdge,
      child: Stack(
        children: [
          MapLibreMap(
            styleString:
                // 'https://api.maptiler.com/maps/openstreetmap/style.json?key=dHNKoVs9jL46w6oUpFt3',
                'https://api.maptiler.com/maps/streets-v2/style.json?key=dHNKoVs9jL46w6oUpFt3',
            initialCameraPosition: const CameraPosition(
              target: LatLng(43.5460, -96.7313), // Default center
              zoom: 11.0,
            ),
            myLocationEnabled: true,
            compassEnabled: false,
            zoomGesturesEnabled: true,
            scrollGesturesEnabled: true,
            rotateGesturesEnabled: true,
            tiltGesturesEnabled: true,
            trackCameraPosition: true,
            onMapCreated: (controller) {
              mapController = controller;
              mapController!.onFeatureDrag.add(_onFeatureDrag);
            },
            onStyleLoadedCallback: _onStyleLoaded,
            // Removed onMapClick for center pin placement
          ),
          if (_pickingState < 2)
            Center(
              child: Container(
                width: 50.0,
                height: 50.0,
                decoration: BoxDecoration(
                  color: _pickingState == 0 ? const Color(0xFF1BA345) : const Color(0xFFFF0000),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4.0),
                  boxShadow: const [
                    BoxShadow(color: Colors.black26, blurRadius: 6.0, offset: Offset(0, 3)),
                  ],
                ),
                child: Center(
                  child: Text(
                    _pickingState == 0 ? 'S' : 'E',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28.0,
                      fontWeight: FontWeight.w900,
                      fontFamily: 'Lato',
                    ),
                  ),
                ),
              ),
            ),
          if (_pickingState < 2)
            Positioned(
              bottom: 20.h,
              left: 0,
              right: 0,
              child: Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF58842),
                    padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                  ),
                  onPressed: _confirmCenterLocation,
                  child: Text(
                    _pickingState == 0 ? 'Confirm Start' : 'Confirm End',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          if (_pickingState == 2)
            Positioned(
              bottom: 20.h,
              left: 20.w,
              child: InkWell(
                onTap: _resetMap,
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(4.r),
                    boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                  ),
                  child: const Icon(Icons.refresh, color: Colors.black87),
                ),
              ),
            ),
          if (_pickingState == 2 && _geofenceText.isNotEmpty)
            Positioned(
              top: 10.h,
              left: 10.w,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20.r),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                  border: Border.all(color: const Color(0xFF4285F4), width: 1.5),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shield, color: Color(0xFF4285F4), size: 16),
                    SizedBox(width: 6.w),
                    Text(
                      _geofenceText,
                      style: const TextStyle(
                        color: Color(0xFF4285F4),
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Positioned(
            top: 10.h,
            right: 10.w,
            child: InkWell(
              onTap: () async {
                if (widget.isFullScreen) {
                  Get.back();
                } else {
                  await Get.to(
                    () => Scaffold(
                      body: SafeArea(
                        child: AfterConfirmMap(isFullScreen: true),
                      ),
                    ),
                  );
                  _syncMarkersFromController();
                }
              },
              child: Container(
                padding: EdgeInsets.all(8.r),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(4.r),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black26,
                      blurRadius: 4,
                    )
                  ],
                ),
                child: Icon(
                  widget.isFullScreen ? Icons.fullscreen_exit : Icons.fullscreen,
                  color: Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _syncMarkersFromController() async {
    if (mapController == null) return;

    LatLng? startCoords;
    LatLng? endCoords;

    if (_ctrl.startLat.value.isNotEmpty && _ctrl.startLng.value.isNotEmpty) {
      double lat = double.tryParse(_ctrl.startLat.value) ?? 0.0;
      double lng = double.tryParse(_ctrl.startLng.value) ?? 0.0;
      if (lat != 0.0 && lng != 0.0) {
        startCoords = LatLng(lat, lng);
      }
    }

    if (_ctrl.endLat.value.isNotEmpty && _ctrl.endLng.value.isNotEmpty) {
      double lat = double.tryParse(_ctrl.endLat.value) ?? 0.0;
      double lng = double.tryParse(_ctrl.endLng.value) ?? 0.0;
      if (lat != 0.0 && lng != 0.0) {
        endCoords = LatLng(lat, lng);
      }
    }

    // 1. Fetch Route FIRST to prevent map flickering during network request
    List<LatLng>? routeGeometry;
    if (startCoords != null && endCoords != null) {
      routeGeometry = await _fetchOsrmRoute([startCoords, endCoords]);
    }

    // 2. Clear Map AFTER network request
    try {
      await mapController!.clearSymbols();
      await mapController!.clearLines();
      await mapController!.removeLayer("geofence_fill");
      await mapController!.removeSource("geofence_source");
    } catch (e) {
      debugPrint('Error clearing map: $e');
    }
    
    _startSymbol = null;
    _endSymbol = null;
    _routeLine = null;

    // 3. Draw Geofence (Bottom Layer)
    if (startCoords != null && endCoords != null) {
      await _drawGeofences(startCoords, endCoords);
    }

    // 2. Draw Route Line (Middle Layer)
    if (routeGeometry != null) {
      _routeLine = await mapController!.addLine(
        LineOptions(
          geometry: routeGeometry,
          lineColor: '#F58842',
          lineWidth: 5.0,
          lineOpacity: 0.9,
          lineJoin: 'round',
        ),
      );
    }

    // 3. Draw Symbols (Top Layer - allows dragging)
    if (startCoords != null) {
      _startSymbol = await mapController!.addSymbol(
        SymbolOptions(
          geometry: startCoords,
          iconImage: 'start-icon',
          iconSize: 1.0,
          iconAnchor: 'center',
          draggable: true,
        ),
      );
    }

    if (endCoords != null) {
      _endSymbol = await mapController!.addSymbol(
        SymbolOptions(
          geometry: endCoords,
          iconImage: 'end-icon',
          iconSize: 1.0,
          iconAnchor: 'center',
          draggable: true,
        ),
      );
      
      if (startCoords != null) {
        await _fitBounds([startCoords, endCoords]);
      }
    } else if (startCoords != null) {
      await mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: startCoords, zoom: 14.0),
        ),
      );
    }
    
    _updatePickingState();
  }

  Future<void> _onStyleLoaded() async {
    if (mapController == null) return;

    if (_ctrl.startLat.value.isEmpty && _ctrl.endLat.value.isEmpty) {
      try {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.always || perm == LocationPermission.whileInUse) {
          final pos = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
          await mapController!.animateCamera(CameraUpdate.newCameraPosition(
            CameraPosition(target: LatLng(pos.latitude, pos.longitude), zoom: 14.0),
          ));
        }
      } catch (_) {}
    }

    await MapIconUtil.loadStartEndIcons(mapController);

    await _syncMarkersFromController();
  }

  Future<void> _confirmCenterLocation() async {
    if (mapController == null) return;
    final cameraPos = mapController!.cameraPosition;
    if (cameraPos == null) return;
    await _handleLocationSelection(cameraPos.target);
  }

  Future<void> _handleLocationSelection(LatLng coordinates) async {
    if (mapController == null) return;

    // Determine location name
    String locationName = 'Unknown Location';
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
          coordinates.latitude, coordinates.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        locationName = place.locality ??
            place.subAdministrativeArea ??
            place.administrativeArea ??
            place.country ??
            'Unknown Location';
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }

    if (_pickingState == 0) {
      // Forcefully clear any stray ghost symbols/lines to ensure a clean slate
      try {
        await mapController!.clearSymbols();
        await mapController!.clearLines();
      } catch (e) {
        debugPrint('Error clearing map: $e');
      }

      // Set Start Location
      _startSymbol = await mapController!.addSymbol(
        SymbolOptions(
          geometry: coordinates,
          iconImage: 'start-icon',
          iconSize: 1.0,
          iconAnchor: 'center',
          draggable: true,
        ),
      );
      _ctrl.startLat.value = coordinates.latitude.toString();
      _ctrl.startLng.value = coordinates.longitude.toString();
      _ctrl.startLocation.value = locationName;
      _updatePickingState();
    } else if (_pickingState == 1) {
      // Set End Location
      _endSymbol = await mapController!.addSymbol(
        SymbolOptions(
          geometry: coordinates,
          iconImage: 'end-icon',
          iconSize: 1.0,
          iconAnchor: 'center',
          draggable: true,
        ),
      );

      // Draw Polyline
      final routeGeometry = await _fetchOsrmRoute([
        _startSymbol!.options.geometry!,
        coordinates,
      ]);

      _ctrl.endLat.value = coordinates.latitude.toString();
      _ctrl.endLng.value = coordinates.longitude.toString();
      _ctrl.endLocation.value = locationName;

      _updatePickingState();
      
      // Full re-sync to ensure correct layer ordering (Fill -> Line -> Symbol)
      await _syncMarkersFromController();
    }
  }

  void _resetMap() async {
    try {
      await mapController!.clearSymbols();
      await mapController!.clearLines();
      await mapController!.removeLayer("geofence_fill");
      await mapController!.removeSource("geofence_source");
    } catch (e) {
      debugPrint('Error clearing map: $e');
    }
    _startSymbol = null;
    _endSymbol = null;
    _routeLine = null;
    _geofenceText = '';
    _ctrl.startLat.value = '';
    _ctrl.startLng.value = '';
    _ctrl.startLocation.value = '';
    _ctrl.endLat.value = '';
    _ctrl.endLng.value = '';
    _ctrl.endLocation.value = '';
    
    _updatePickingState();
  }

  void _onFeatureDrag(
    Point<double> point,
    LatLng origin,
    LatLng current,
    LatLng delta,
    String id,
    dynamic annotation,
    DragEventType eventType,
  ) async {
    if (eventType == DragEventType.start && annotation is Symbol) {
      await mapController!.updateSymbol(
          annotation, const SymbolOptions(iconSize: 2.5, iconOffset: Offset(0, 0)));
      return;
    }

    if (eventType != DragEventType.end) return;

    if (annotation is Symbol) {
      await mapController!.updateSymbol(
          annotation, const SymbolOptions(iconSize: 1.0, iconOffset: Offset(0, 0)));
    }

    final LatLng newCoords = current;
    String locationName = 'Unknown Location';
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
          newCoords.latitude, newCoords.longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        locationName = place.locality ??
            place.subAdministrativeArea ??
            place.administrativeArea ??
            place.country ??
            'Unknown Location';
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }

    if (_startSymbol != null && id == _startSymbol!.id) {
      _ctrl.startLat.value = newCoords.latitude.toString();
      _ctrl.startLng.value = newCoords.longitude.toString();
      _ctrl.startLocation.value = locationName;
    } else if (_endSymbol != null && id == _endSymbol!.id) {
      _ctrl.endLat.value = newCoords.latitude.toString();
      _ctrl.endLng.value = newCoords.longitude.toString();
      _ctrl.endLocation.value = locationName;
    }

    // Trigger full redraw so lines and geofences recalculate perfectly
    await _syncMarkersFromController();
  }

  Future<void> _fitBounds(List<LatLng> points) async {
    if (mapController == null || points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    await mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        left: 50,
        right: 50,
        top: 50,
        bottom: 50,
      ),
      duration: const Duration(milliseconds: 1000), // Smooth animation
    );
  }

  static const String _osrmBase =
      'https://router.project-osrm.org/route/v1/driving';

  Future<List<LatLng>> _fetchOsrmRoute(List<LatLng> points) async {
    final coordStr =
        points.map((p) => '${p.longitude},${p.latitude}').join(';');
    final uri =
        Uri.parse('$_osrmBase/$coordStr?overview=full&geometries=geojson');

    for (int attempt = 0; attempt <= 2; attempt++) {
      try {
        final response = await http.get(uri).timeout(const Duration(seconds: 10));

        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          final routes = data['routes'] as List?;
          if (routes != null && routes.isNotEmpty) {
            final routeData = routes[0] as Map<String, dynamic>;
            if (routeData['distance'] != null) {
              _routeDistanceMeters = (routeData['distance'] as num).toDouble();
            }
            final geometry = routeData['geometry'] as Map<String, dynamic>;
            final coords = geometry['coordinates'] as List;
            return coords
                .map<LatLng>((c) =>
                    LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
                .toList();
          }
        }
      } catch (e) {
        debugPrint('OSRM attempt ${attempt + 1} failed: $e');
        if (attempt < 2) {
          await Future.delayed(Duration(milliseconds: 500 * (attempt + 1)));
        }
      }
    }

    return List.from(points);
  }

  Future<void> _drawGeofences(LatLng start, LatLng end) async {
    if (mapController == null) return;

    try {
      await mapController!.removeLayer("geofence_fill");
      await mapController!.removeSource("geofence_source");
    } catch (e) {
      // Ignored if they don't exist yet
    }

    double radius = _routeDistanceMeters / 2.0;
    if (radius < 200.0) radius = 200.0;

    if (radius >= 1000) {
      _geofenceText = 'Radius: ${(radius / 1000).toStringAsFixed(1)}km';
    } else {
      _geofenceText = 'Radius: ${radius.toStringAsFixed(0)}m';
    }

    double midLat = (start.latitude + end.latitude) / 2.0;
    double midLng = (start.longitude + end.longitude) / 2.0;
    LatLng midpoint = LatLng(midLat, midLng);

    final polygon = _generateCircleGeometry(midpoint, radius);

    final geojson = {
      "type": "Feature",
      "geometry": {
        "type": "Polygon",
        "coordinates": [
          polygon.map((latlng) => [latlng.longitude, latlng.latitude]).toList()
        ]
      }
    };

    await mapController!.addGeoJsonSource("geofence_source", geojson);
    await mapController!.addFillLayer(
      "geofence_source",
      "geofence_fill",
      const FillLayerProperties(
        fillColor: '#4285F4',
        fillOpacity: 0.2,
      ),
      enableInteraction: false,
    );
    if (mounted) setState(() {});
  }

  List<LatLng> _generateCircleGeometry(LatLng center, double radiusInMeters, {int points = 64}) {
    final List<LatLng> coords = [];
    const double earthRadius = 6378137.0;
    final double latA = center.latitude * pi / 180.0;
    final double lonA = center.longitude * pi / 180.0;
    final double d = radiusInMeters / earthRadius;

    for (int i = 0; i < points; i++) {
      final double bearing = i * 360 / points;
      final double bearingRad = bearing * pi / 180.0;

      final double latB = asin(sin(latA) * cos(d) + cos(latA) * sin(d) * cos(bearingRad));
      final double lonB = lonA + atan2(sin(bearingRad) * sin(d) * cos(latA), cos(d) - sin(latA) * sin(latB));

      coords.add(LatLng(latB * 180.0 / pi, lonB * 180.0 / pi));
    }
    coords.add(coords.first);
    return coords;
  }
}
