import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const MyApp());
}

// ================= APP =================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kocaeli Eczane',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const MainPage(),
    );
  }
}

// ================= MAIN =================

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int index = 0;

  final pages = const [
    MapPage(),
    PharmacyPage(),
    ContactPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[index],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: index,
        selectedItemColor: Colors.green,
        onTap: (i) => setState(() => index = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.map), label: "Harita"),
          BottomNavigationBarItem(
              icon: Icon(Icons.local_pharmacy), label: "Eczaneler"),
          BottomNavigationBarItem(icon: Icon(Icons.mail), label: "İletişim"),
        ],
      ),
    );
  }
}

// ================= DATA =================

class Pharmacy {
  final String name;
  final String phone;
  final double lat;
  final double lng;

  Pharmacy(this.name, this.phone, this.lat, this.lng);
}

final List<Pharmacy> pharmacies = [
  Pharmacy("Merkez Eczanesi", "02621111111", 40.7667, 29.9169),
  Pharmacy("Yahya Kaptan Eczanesi", "02622222222", 40.7642, 29.9402),
  Pharmacy("Symbol AVM Eczanesi", "02623333333", 40.7715, 29.9218),
];

// ================= MAP =================

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  Position? userLocation;
  Pharmacy? nearest;

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  // KONUM AL
  Future<void> getLocation() async {
    LocationPermission permission =
        await Geolocator.requestPermission();

    if (permission == LocationPermission.denied) return;

    final pos = await Geolocator.getCurrentPosition();

    setState(() {
      userLocation = pos;
      findNearest();
    });
  }

  // EN YAKIN
  void findNearest() {
    if (userLocation == null) return;

    double min = double.infinity;

    for (var p in pharmacies) {
      double d = Geolocator.distanceBetween(
        userLocation!.latitude,
        userLocation!.longitude,
        p.lat,
        p.lng,
      );

      if (d < min) {
        min = d;
        nearest = p;
      }
    }
  }

  // YOL TARİFİ
  Future<void> openMap(double lat, double lng) async {
    final url =
        "https://www.google.com/maps/dir/?api=1&destination=$lat,$lng";

    await launchUrl(Uri.parse(url));
  }

  // ARA
  Future<void> call(String phone) async {
    await launchUrl(Uri.parse("tel:$phone"));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Harita")),
      body: Column(
        children: [
          // HARİTA
          Expanded(
            child: FlutterMap(
              options: MapOptions(
                initialCenter: const LatLng(40.7667, 29.9169),
                initialZoom: 13,
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.kocaeli_eczane',
                ),

                // PINLER
                MarkerLayer(
                  markers: [
                    // USER
                    if (userLocation != null)
                      Marker(
                        point: LatLng(
                          userLocation!.latitude,
                          userLocation!.longitude,
                        ),
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.person_pin_circle,
                            color: Colors.blue, size: 40),
                      ),

                    // PHARMACY
                    ...pharmacies.map(
                      (p) => Marker(
                        point: LatLng(p.lat, p.lng),
                        width: 40,
                        height: 40,
                        child: const Icon(Icons.location_on,
                            color: Colors.red, size: 40),
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),

          // EN YAKIN PANEL
          if (nearest != null)
            Container(
              padding: const EdgeInsets.all(12),
              color: Colors.green.shade50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("En Yakın Eczane",
                            style: TextStyle(
                                fontWeight: FontWeight.bold)),
                        Text(nearest!.name),
                      ]),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.navigation,
                            color: Colors.green),
                        onPressed: () => openMap(
                            nearest!.lat, nearest!.lng),
                      ),
                      IconButton(
                        icon: const Icon(Icons.call,
                            color: Colors.green),
                        onPressed: () => call(nearest!.phone),
                      ),
                    ],
                  )
                ],
              ),
            )
        ],
      ),
    );
  }
}

// ================= LIST =================

class PharmacyPage extends StatelessWidget {
  const PharmacyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Eczaneler")),
      body: ListView.builder(
        itemCount: pharmacies.length,
        itemBuilder: (c, i) {
          final p = pharmacies[i];

          return Card(
            child: ListTile(
              leading:
                  const Icon(Icons.local_pharmacy, color: Colors.green),
              title: Text(p.name),
              subtitle: Text(p.phone),
            ),
          );
        },
      ),
    );
  }
}

// ================= CONTACT =================

class ContactPage extends StatelessWidget {
  const ContactPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("İletişim")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: const [
          TextField(
              decoration: InputDecoration(
                  labelText: "Ad Soyad",
                  border: OutlineInputBorder())),
          SizedBox(height: 12),
          TextField(
              decoration: InputDecoration(
                  labelText: "E-Posta",
                  border: OutlineInputBorder())),
          SizedBox(height: 12),
          TextField(
              maxLines: 4,
              decoration: InputDecoration(
                  labelText: "Mesaj",
                  border: OutlineInputBorder())),
        ]),
      ),
    );
  }
}
