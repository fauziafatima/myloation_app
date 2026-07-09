import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:async';
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: MapScreen(),
    );
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  GoogleMapController? mapController;
  Timer? timer;
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};

  List<LatLng> routePoints = [];

  LatLng currentPosition = const LatLng(23.8103,90.4125);
  Position? currentLocation;
  @override
  void initState() {
    super.initState();

    getCurrentLocation();

    timer = Timer.periodic(
      const Duration(seconds: 10),
          (timer) {
        getCurrentLocation();
      },
    );
  }

  Future<void> getCurrentLocation() async {

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if(!serviceEnabled){
      return;
    }

    LocationPermission permission =
    await Geolocator.checkPermission();

    if(permission==LocationPermission.denied){
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition();

    setState(() {
      currentLocation = position;

      currentPosition = LatLng(
        position.latitude,
        position.longitude,
      );
      routePoints.add(currentPosition);

      polylines.clear();

      polylines.add(
        Polyline(
          polylineId: const PolylineId("route"),
          points: routePoints,
          color: Colors.blue,
          width: 5,
        ),
      );
      markers.clear();

      markers.add(
        Marker(
          markerId: const MarkerId("current"),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueBlue,
          ),
          position: currentPosition,
          infoWindow: InfoWindow(
            title: "Current Location",
            snippet:
            "Latitude: ${position.latitude.toStringAsFixed(6)}\n"
                "Longitude: ${position.longitude.toStringAsFixed(6)}",
          ),
        ),
      );
    });

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentPosition,16),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Current Location"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),

      body: Column(
        children: [

          Expanded(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: currentPosition,
                zoom: 15,
              ),

              markers: markers,
              polylines: polylines,
              myLocationEnabled: true,

              myLocationButtonEnabled: true,

              onMapCreated: (controller) {
                mapController = controller;
              },
            ),
          ),

          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(10),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                  blurRadius: 6,
                  color: Colors.black26,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const Text(
                  "Current Coordinates",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Latitude : ${currentLocation?.latitude.toStringAsFixed(6)}",
                ),

                Text(
                  "Longitude : ${currentLocation?.longitude.toStringAsFixed(6)}",
                ),

              ],
            ),
          ),

        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: getCurrentLocation,
        icon: const Icon(Icons.my_location),
        label: const Text("Current"),
      ),
    );
  }
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
}