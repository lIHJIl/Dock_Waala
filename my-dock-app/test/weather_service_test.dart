import 'dart:convert';
import 'package:dock_waala/features/weather/weather_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('WeatherService parses Open-Meteo geocoding and forecast JSON', () async {
    final mockClient = MockClient((request) async {
      if (request.url.host == 'geocoding-api.open-meteo.com') {
        return http.Response(
          jsonEncode({
            'results': [
              {'name': 'New Delhi', 'latitude': 28.6139, 'longitude': 77.2090}
            ]
          }),
          200,
        );
      }
      if (request.url.host == 'api.open-meteo.com') {
        return http.Response(
          jsonEncode({
            'current': {'temperature_2m': 24.6, 'weather_code': 0}
          }),
          200,
        );
      }
      return http.Response('Not found', 404);
    });

    final service = WeatherService(client: mockClient);
    final snapshot = await service.fetchByCity('New Delhi');

    expect(snapshot, isNotNull);
    expect(snapshot!.city, 'New Delhi');
    expect(snapshot.temperatureC, 24.6);
    expect(snapshot.conditionLabel, 'Clear');
  });
}
