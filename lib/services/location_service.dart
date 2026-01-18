import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'dart:developer' as developer;

class LocationService {
  /// Check if location services are enabled
  Future<bool> isLocationServiceEnabled() async {
    bool enabled = await Geolocator.isLocationServiceEnabled();
    developer.log('Location service enabled: $enabled', name: 'LocationService');
    return enabled;
  }

  /// Check and request location permission
  Future<bool> checkAndRequestPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    developer.log('Current permission: $permission', name: 'LocationService');
    
    if (permission == LocationPermission.denied) {
      developer.log('Requesting permission...', name: 'LocationService');
      permission = await Geolocator.requestPermission();
      developer.log('Permission after request: $permission', name: 'LocationService');
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      developer.log('Permission denied forever', name: 'LocationService');
      return false;
    }
    
    return true;
  }

  /// Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location service is enabled
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        developer.log('Location service not enabled', name: 'LocationService');
        return null;
      }

      // Check and request permission
      bool hasPermission = await checkAndRequestPermission();
      if (!hasPermission) {
        developer.log('No location permission', name: 'LocationService');
        return null;
      }

      // Get current position
      developer.log('Fetching current position...', name: 'LocationService');
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 100,
        ),
      );

      developer.log('Position: ${position.latitude}, ${position.longitude}', name: 'LocationService');
      return position;
    } catch (e) {
      developer.log('Error getting location: $e', name: 'LocationService');
      return null;
    }
  }

  /// Get address from coordinates
  Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      developer.log('Getting address for: $latitude, $longitude', name: 'LocationService');
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks.first;
        developer.log('Placemark: ${place.toString()}', name: 'LocationService');
        
        // Build address string
        String city = place.locality ?? place.subAdministrativeArea ?? '';
        String country = place.country ?? '';
        
        if (city.isNotEmpty && country.isNotEmpty) {
          return '$city, $country';
        } else if (city.isNotEmpty) {
          return city;
        } else if (country.isNotEmpty) {
          return country;
        }
      }
      
      // Fallback to coordinates if no address found
      return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
    } catch (e) {
      developer.log('Error getting address: $e', name: 'LocationService');
      // Return coordinates as fallback
      return '${latitude.toStringAsFixed(4)}, ${longitude.toStringAsFixed(4)}';
    }
  }

  /// Get current location as formatted address
  Future<String> getCurrentLocationAddress() async {
    try {
      developer.log('Getting current location address...', name: 'LocationService');
      Position? position = await getCurrentLocation();
      
      if (position == null) {
        developer.log('Position is null', name: 'LocationService');
        return 'Location unavailable';
      }

      String address = await getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      developer.log('Final address: $address', name: 'LocationService');
      return address;
    } catch (e) {
      developer.log('Error getting location address: $e', name: 'LocationService');
      return 'Location unavailable';
    }
  }
}
