import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_riverpod/flutter_riverpod.dart';

final placesServiceProvider = Provider<GooglePlacesService>((ref) {
  return GooglePlacesService();
});

class GooglePlacesService {
  // Using the API key from AndroidManifest.xml for development.
  // In production, this should be securely fetched or injected via env vars.
  static const String _apiKey = 'AIzaSyBgTjQQHlRJSktKziOQetiB2x9L7xyfzRU';
  static const String _baseUrl = 'https://maps.googleapis.com/maps/api/place';

  Future<List<PlacePrediction>> getAutocompletePredictions(String input) async {
    if (input.isEmpty) return [];

    final url = Uri.parse('$_baseUrl/autocomplete/json?input=$input&key=$_apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == 'OK') {
        final List predictions = json['predictions'];
        return predictions.map((p) => PlacePrediction.fromJson(p)).toList();
      }
    }
    return [];
  }

  Future<PlaceDetails?> getPlaceDetails(String placeId) async {
    final url = Uri.parse('$_baseUrl/details/json?place_id=$placeId&key=$_apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      if (json['status'] == 'OK') {
        return PlaceDetails.fromJson(json['result']);
      }
    }
    return null;
  }
}

class PlacePrediction {
  final String description;
  final String placeId;

  PlacePrediction({required this.description, required this.placeId});

  factory PlacePrediction.fromJson(Map<String, dynamic> json) {
    return PlacePrediction(
      description: json['description'],
      placeId: json['place_id'],
    );
  }
}

class PlaceDetails {
  final double lat;
  final double lng;
  final String name;

  PlaceDetails({required this.lat, required this.lng, required this.name});

  factory PlaceDetails.fromJson(Map<String, dynamic> json) {
    return PlaceDetails(
      lat: json['geometry']['location']['lat'],
      lng: json['geometry']['location']['lng'],
      name: json['name'] ?? json['formatted_address'] ?? 'Unknown Location',
    );
  }
}
