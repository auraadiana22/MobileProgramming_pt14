import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class Pertemuan14Page extends StatefulWidget {
  const Pertemuan14Page({super.key});

  @override
  State<Pertemuan14Page> createState() => _Pertemuan14PageState();
}

class _Pertemuan14PageState extends State<Pertemuan14Page> {
  final LatLng start = LatLng(-6.200000, 106.816666); // Jakarta
  final LatLng end = LatLng(-6.175392, 106.827153); // Monas

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Navigasi OpenStreetMap"),
        backgroundColor: Colors.green,
      ),

      body: Column(
        children: [
          // 🗺️ MAP SECTION
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(initialCenter: start, initialZoom: 12),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                    ),

                    MarkerLayer(
                      markers: [
                        Marker(
                          point: start,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.my_location,
                            color: Colors.blue,
                            size: 40,
                          ),
                        ),
                        Marker(
                          point: end,
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(blurRadius: 6, color: Colors.black12)],
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Icon(Icons.directions, color: Colors.green),
                    Text("26.2 km"),
                    Text("Jarak"),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.timer, color: Colors.orange),
                    Text("25 menit"),
                    Text("Estimasi"),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.speed, color: Colors.blue),
                    Text("40 km/jam"),
                    Text("Kecepatan"),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.search),
                  label: const Text("Cari Tempat"),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.pin_drop),
                  label: const Text("Koordinat"),
                ),
                ElevatedButton.icon(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  icon: const Icon(Icons.close),
                  label: const Text("Hapus"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
