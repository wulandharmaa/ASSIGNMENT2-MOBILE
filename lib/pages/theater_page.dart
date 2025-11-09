import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class TheaterPage extends StatefulWidget {
  const TheaterPage({Key? key}) : super(key: key);

  @override
  State<TheaterPage> createState() => _TheaterPageState();
}

class _TheaterPageState extends State<TheaterPage> {
  String _selectedCity = 'Fetching location...';
  bool _isLoading = true;

  final List<String> _cities = ['Medan', 'Jakarta', 'Surabaya', 'Bandung', 'Bali'];
  final Map<String, List<String>> _theaters = {
    'Medan': ['XI Cinema', 'Pondok Kelapa 21', 'CGV', 'Cinepolis', 'CP Mall', 'Hermes'],
    'Jakarta': ['XXI Senayan', 'CGV Central Park', 'Kuningan City', 'Epicentrum XXI'],
    'Surabaya': ['Tunjungan Plaza XXI', 'CGV Marvell', 'Cinepolis Galaxy Mall'],
    'Bandung': ['Braga XXI', 'Trans Studio XXI'],
    'Bali': ['Beachwalk XXI', 'Denpasar Cinepolis']
  };

  @override
  void initState() {
    super.initState();
    _determinePosition();
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _selectedCity = 'Location services disabled';
        _isLoading = false;
      });
      return;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          _selectedCity = 'Location permission denied';
          _isLoading = false;
        });
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      setState(() {
        _selectedCity = 'Permission permanently denied';
        _isLoading = false;
      });
      return;
    }

    Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);
    String city = placemarks.first.locality ?? 'Unknown location';

    setState(() {
      _selectedCity = city;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1A40),
        title: const Text('THEATER', style: TextStyle(color: Colors.amber, fontWeight: FontWeight.bold)),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.amber),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: _isLoading
                      ? const Text('Fetching location...', style: TextStyle(color: Colors.white))
                      : DropdownButton<String>(
                          dropdownColor: Colors.grey[900],
                          value: _cities.contains(_selectedCity) ? _selectedCity : _cities.first,
                          icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                          underline: const SizedBox(),
                          style: const TextStyle(color: Colors.white, fontSize: 16),
                          items: _cities.map((String city) {
                            return DropdownMenuItem<String>(
                              value: city,
                              child: Text(city, style: const TextStyle(color: Colors.white)),
                            );
                          }).toList(),
                          onChanged: (String? newCity) {
                            setState(() {
                              _selectedCity = newCity!;
                            });
                          },
                        ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: _theaters[_selectedCity]?.map((theater) {
                      return Card(
                        color: Colors.grey[850],
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          title: Text(theater, style: const TextStyle(color: Colors.white, fontSize: 16)),
                          trailing: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                        ),
                      );
                    }).toList() ??
                    [],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
