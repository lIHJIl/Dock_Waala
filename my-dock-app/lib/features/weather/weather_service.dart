import 'dart:convert';
import 'package:http/http.dart' as http;

class WeatherSnapshot {
  final String city;
  final double temperatureC;
  final int weatherCode;
  final int? humidity;
  final double? windSpeedKmh;
  final double? pressureHpa;
  final DateTime? sunrise;
  final DateTime? sunset;

  const WeatherSnapshot({
    required this.city,
    required this.temperatureC,
    required this.weatherCode,
    this.humidity,
    this.windSpeedKmh,
    this.pressureHpa,
    this.sunrise,
    this.sunset,
  });

  String get conditionLabel {
    if (weatherCode == 0) return 'Clear';
    if (weatherCode <= 3) return 'Cloudy';
    if (weatherCode <= 48) return 'Fog';
    if (weatherCode <= 67) return 'Rain';
    if (weatherCode <= 77) return 'Snow';
    if (weatherCode <= 82) return 'Showers';
    return 'Storm';
  }
}

/// Opt-in Open-Meteo weather client (no API key or location permission needed).
class WeatherService {
  final http.Client _client;

  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<WeatherSnapshot?> fetchByCity(String city) async {
    final trimmed = city.trim();
    if (trimmed.isEmpty) return null;

    final geoUri = Uri.https(
      'geocoding-api.open-meteo.com',
      '/v1/search',
      {'name': trimmed, 'count': '1', 'language': 'en', 'format': 'json'},
    );
    final geoRes = await _client.get(geoUri);
    if (geoRes.statusCode != 200) return null;

    final geoJson = jsonDecode(geoRes.body) as Map<String, dynamic>;
    final results = geoJson['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) return null;

    final first = results.first as Map<String, dynamic>;
    final lat = (first['latitude'] as num).toDouble();
    final lon = (first['longitude'] as num).toDouble();
    final resolvedName = (first['name'] as String?) ?? trimmed;

    final forecastUri = Uri.https(
      'api.open-meteo.com',
      '/v1/forecast',
      {
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        'current':
            'temperature_2m,weather_code,relative_humidity_2m,wind_speed_10m,surface_pressure',
        'daily': 'sunrise,sunset',
        'timezone': 'auto',
      },
    );
    final forecastRes = await _client.get(forecastUri);
    if (forecastRes.statusCode != 200) return null;

    final forecastJson = jsonDecode(forecastRes.body) as Map<String, dynamic>;
    final current = forecastJson['current'] as Map<String, dynamic>?;
    if (current == null) return null;

    final daily = forecastJson['daily'] as Map<String, dynamic>?;
    DateTime? sunrise;
    DateTime? sunset;
    if (daily != null) {
      final sunriseList = daily['sunrise'] as List<dynamic>?;
      final sunsetList = daily['sunset'] as List<dynamic>?;
      if (sunriseList != null && sunriseList.isNotEmpty) {
        sunrise = DateTime.tryParse(sunriseList.first.toString());
      }
      if (sunsetList != null && sunsetList.isNotEmpty) {
        sunset = DateTime.tryParse(sunsetList.first.toString());
      }
    }

    return WeatherSnapshot(
      city: resolvedName,
      temperatureC: (current['temperature_2m'] as num).toDouble(),
      weatherCode: (current['weather_code'] as num).toInt(),
      humidity: (current['relative_humidity_2m'] as num?)?.round(),
      windSpeedKmh: (current['wind_speed_10m'] as num?)?.toDouble(),
      pressureHpa: (current['surface_pressure'] as num?)?.toDouble(),
      sunrise: sunrise,
      sunset: sunset,
    );
  }
}
