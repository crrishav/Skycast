import 'dart:convert';
import 'package:http/http.dart' as http;

Future<double> fetchweather({
  required double latitude,
  required double longitude,
}) async {
  final url = Uri.parse(
    "https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current_weather=true",
  );

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data["current_weather"]["temperature"];
  } else {
    throw Exception("API CAUSED AN ERROR");
  }
}
