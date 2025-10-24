import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:skycast/api/fetchweather.dart';
import 'package:skycast/api/getlocation.dart';
import 'package:geocoding/geocoding.dart';

class Homescreen extends StatefulWidget {
  const Homescreen({super.key});

  @override
  State<Homescreen> createState() => _HomescreenState();
}

class _HomescreenState extends State<Homescreen> {
  double? temp;
  bool isloading = false;
  String locationName = '';

  @override
  void initState() {
    super.initState();

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    loadWeatherWithLocation();
  }

  Future<String> getCityName(double latitude, double longitude) async {
    List<Placemark> placemark = await placemarkFromCoordinates(
      latitude,
      longitude,
    );

    if (placemark.isNotEmpty) {
      return placemark.first.locality ?? '';
    } else {
      return '';
    }
  }

  Future<void> loadWeatherWithLocation() async {
    setState(() => isloading = true);
    try {
      Position pos = await getlocation();
      double weathertemp = await fetchweather(
        latitude: pos.latitude,
        longitude: pos.longitude,
      );
      String city = await getCityName(pos.latitude, pos.longitude);
      print("Got location: ${pos.latitude}, ${pos.longitude}");
      print("Fetched temp: $weathertemp");

      setState(() {
        temp = weathertemp;
        locationName = city;
        isloading = false;
      });
    } catch (e) {
      setState(() => isloading = false);
      throw Exception('error: $e');
    }
  }

  IconData getWeatherIcon(temp) {
    if (temp == null) {
      return Icons.help_outline;
    } else if (temp < 10) {
      return Icons.ac_unit;
    } else if (temp < 25) {
      return Icons.cloud;
    } else {
      return Icons.wb_sunny;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text(
          "Skycast",
          style: GoogleFonts.notoSans(fontSize: 40, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: Center(
        child: RefreshIndicator(
          onRefresh: loadWeatherWithLocation,
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    top: 8.0,
                    right: 8.0,
                    left: 8.0,
                  ),
                  child: Icon(
                    getWeatherIcon(temp),
                    size: 250,
                    color: Colors.white,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(
                    left: 8.0,
                    right: 8.0,
                    bottom: 8.0,
                  ),
                  child: Text(
                    isloading
                        ? "Loading weather"
                        : temp == null
                        ? ""
                        : "The current temperature in $locationName is $temp°C",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.roboto(
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
