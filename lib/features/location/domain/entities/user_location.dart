import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A city Rasa works in. Rasa is open all over India: every city here can be
/// picked, and feeds are nearest-first, so a city with no spas yet still
/// shows the closest ones (with their distance).
class RasaCity extends Equatable {
  const RasaCity(
    this.name,
    this.lat,
    this.lng, {
    this.state = '',
    this.live = true,
  });
  final String name;
  final double lat;
  final double lng;
  final String state;
  final bool live;

  @override
  List<Object?> get props => [name];
}

/// Shared with the partner desk's city list (same names and spelling).
/// Big cities first: the picker shows the first [kPopularCityCount] as
/// "popular" before anyone types.
const kRasaCities = <RasaCity>[
  RasaCity('Mumbai', 19.076, 72.8777, state: 'Maharashtra'),
  RasaCity('Delhi', 28.6139, 77.209, state: 'Delhi'),
  RasaCity('Bengaluru', 12.9716, 77.5946, state: 'Karnataka'),
  RasaCity('Hyderabad', 17.385, 78.4867, state: 'Telangana'),
  RasaCity('Ahmedabad', 23.0225, 72.5714, state: 'Gujarat'),
  RasaCity('Chennai', 13.0827, 80.2707, state: 'Tamil Nadu'),
  RasaCity('Kolkata', 22.5726, 88.3639, state: 'West Bengal'),
  RasaCity('Pune', 18.5204, 73.8567, state: 'Maharashtra'),
  RasaCity('Jaipur', 26.9124, 75.7873, state: 'Rajasthan'),
  RasaCity('Surat', 21.1702, 72.8311, state: 'Gujarat'),
  RasaCity('Lucknow', 26.8467, 80.9462, state: 'Uttar Pradesh'),
  RasaCity('Kanpur', 26.4499, 80.3319, state: 'Uttar Pradesh'),
  RasaCity('Nagpur', 21.1458, 79.0882, state: 'Maharashtra'),
  RasaCity('Indore', 22.7196, 75.8577, state: 'Madhya Pradesh'),
  RasaCity('Bhopal', 23.2599, 77.4126, state: 'Madhya Pradesh'),
  RasaCity('Thane', 19.2183, 72.9781, state: 'Maharashtra'),
  RasaCity('Navi Mumbai', 19.033, 73.0297, state: 'Maharashtra'),
  RasaCity('Visakhapatnam', 17.6868, 83.2185, state: 'Andhra Pradesh'),
  RasaCity('Patna', 25.5941, 85.1376, state: 'Bihar'),
  RasaCity('Vadodara', 22.3072, 73.1812, state: 'Gujarat'),
  RasaCity('Ghaziabad', 28.6692, 77.4538, state: 'Uttar Pradesh'),
  RasaCity('Noida', 28.5355, 77.391, state: 'Uttar Pradesh'),
  RasaCity('Gurugram', 28.4595, 77.0266, state: 'Haryana'),
  RasaCity('Faridabad', 28.4089, 77.3178, state: 'Haryana'),
  RasaCity('Ludhiana', 30.901, 75.8573, state: 'Punjab'),
  RasaCity('Agra', 27.1767, 78.0081, state: 'Uttar Pradesh'),
  RasaCity('Nashik', 19.9975, 73.7898, state: 'Maharashtra'),
  RasaCity('Meerut', 28.9845, 77.7064, state: 'Uttar Pradesh'),
  RasaCity('Rajkot', 22.3039, 70.8022, state: 'Gujarat'),
  RasaCity('Varanasi', 25.3176, 82.9739, state: 'Uttar Pradesh'),
  RasaCity('Srinagar', 34.0837, 74.7973, state: 'Jammu and Kashmir'),
  RasaCity('Jammu', 32.7266, 74.857, state: 'Jammu and Kashmir'),
  RasaCity('Chhatrapati Sambhajinagar', 19.8762, 75.3433, state: 'Maharashtra'),
  RasaCity('Dhanbad', 23.7957, 86.4304, state: 'Jharkhand'),
  RasaCity('Amritsar', 31.634, 74.8723, state: 'Punjab'),
  RasaCity('Prayagraj', 25.4358, 81.8463, state: 'Uttar Pradesh'),
  RasaCity('Ranchi', 23.3441, 85.3096, state: 'Jharkhand'),
  RasaCity('Jamshedpur', 22.8046, 86.2029, state: 'Jharkhand'),
  RasaCity('Howrah', 22.5958, 88.2636, state: 'West Bengal'),
  RasaCity('Coimbatore', 11.0168, 76.9558, state: 'Tamil Nadu'),
  RasaCity('Jabalpur', 23.1815, 79.9864, state: 'Madhya Pradesh'),
  RasaCity('Gwalior', 26.2183, 78.1828, state: 'Madhya Pradesh'),
  RasaCity('Ujjain', 23.1765, 75.7885, state: 'Madhya Pradesh'),
  RasaCity('Sagar', 23.8388, 78.7378, state: 'Madhya Pradesh'),
  RasaCity('Ratlam', 23.3315, 75.0367, state: 'Madhya Pradesh'),
  RasaCity('Dewas', 22.9676, 76.0534, state: 'Madhya Pradesh'),
  RasaCity('Satna', 24.6005, 80.8322, state: 'Madhya Pradesh'),
  RasaCity('Rewa', 24.5362, 81.3037, state: 'Madhya Pradesh'),
  RasaCity('Chhindwara', 22.0574, 78.9382, state: 'Madhya Pradesh'),
  RasaCity('Vidisha', 23.5251, 77.8081, state: 'Madhya Pradesh'),
  RasaCity('Narmadapuram', 22.7519, 77.7289, state: 'Madhya Pradesh'),
  RasaCity('Vijayawada', 16.5062, 80.648, state: 'Andhra Pradesh'),
  RasaCity('Guntur', 16.3067, 80.4365, state: 'Andhra Pradesh'),
  RasaCity('Tirupati', 13.6288, 79.4192, state: 'Andhra Pradesh'),
  RasaCity('Nellore', 14.4426, 79.9865, state: 'Andhra Pradesh'),
  RasaCity('Rajamahendravaram', 17.0005, 81.804, state: 'Andhra Pradesh'),
  RasaCity('Jodhpur', 26.2389, 73.0243, state: 'Rajasthan'),
  RasaCity('Udaipur', 24.5854, 73.7125, state: 'Rajasthan'),
  RasaCity('Kota', 25.2138, 75.8648, state: 'Rajasthan'),
  RasaCity('Ajmer', 26.4499, 74.6399, state: 'Rajasthan'),
  RasaCity('Bikaner', 28.0229, 73.3119, state: 'Rajasthan'),
  RasaCity('Madurai', 9.9252, 78.1198, state: 'Tamil Nadu'),
  RasaCity('Tiruchirappalli', 10.7905, 78.7047, state: 'Tamil Nadu'),
  RasaCity('Salem', 11.6643, 78.146, state: 'Tamil Nadu'),
  RasaCity('Tiruppur', 11.1085, 77.3411, state: 'Tamil Nadu'),
  RasaCity('Erode', 11.341, 77.7172, state: 'Tamil Nadu'),
  RasaCity('Tirunelveli', 8.7139, 77.7567, state: 'Tamil Nadu'),
  RasaCity('Vellore', 12.9165, 79.1325, state: 'Tamil Nadu'),
  RasaCity('Raipur', 21.2514, 81.6296, state: 'Chhattisgarh'),
  RasaCity('Bhilai', 21.1938, 81.3509, state: 'Chhattisgarh'),
  RasaCity('Bilaspur', 22.0797, 82.1409, state: 'Chhattisgarh'),
  RasaCity('Guwahati', 26.1445, 91.7362, state: 'Assam'),
  RasaCity('Chandigarh', 30.7333, 76.7794, state: 'Chandigarh'),
  RasaCity('Mohali', 30.7046, 76.7179, state: 'Punjab'),
  RasaCity('Panchkula', 30.6942, 76.8606, state: 'Haryana'),
  RasaCity('Jalandhar', 31.326, 75.5762, state: 'Punjab'),
  RasaCity('Patiala', 30.3398, 76.3869, state: 'Punjab'),
  RasaCity('Bathinda', 30.211, 74.9455, state: 'Punjab'),
  RasaCity('Solapur', 17.6599, 75.9064, state: 'Maharashtra'),
  RasaCity('Kolhapur', 16.705, 74.2433, state: 'Maharashtra'),
  RasaCity('Amravati', 20.9374, 77.7796, state: 'Maharashtra'),
  RasaCity('Nanded', 19.1383, 77.321, state: 'Maharashtra'),
  RasaCity('Hubballi', 15.3647, 75.124, state: 'Karnataka'),
  RasaCity('Mysuru', 12.2958, 76.6394, state: 'Karnataka'),
  RasaCity('Mangaluru', 12.9141, 74.856, state: 'Karnataka'),
  RasaCity('Belagavi', 15.8497, 74.4977, state: 'Karnataka'),
  RasaCity('Bareilly', 28.367, 79.4304, state: 'Uttar Pradesh'),
  RasaCity('Aligarh', 27.8974, 78.088, state: 'Uttar Pradesh'),
  RasaCity('Moradabad', 28.8386, 78.7733, state: 'Uttar Pradesh'),
  RasaCity('Saharanpur', 29.968, 77.5552, state: 'Uttar Pradesh'),
  RasaCity('Gorakhpur', 26.7606, 83.3732, state: 'Uttar Pradesh'),
  RasaCity('Jhansi', 25.4484, 78.5685, state: 'Uttar Pradesh'),
  RasaCity('Mathura', 27.4924, 77.6737, state: 'Uttar Pradesh'),
  RasaCity('Ayodhya', 26.7922, 82.1998, state: 'Uttar Pradesh'),
  RasaCity('Bhubaneswar', 20.2961, 85.8245, state: 'Odisha'),
  RasaCity('Cuttack', 20.4625, 85.883, state: 'Odisha'),
  RasaCity('Rourkela', 22.2604, 84.8536, state: 'Odisha'),
  RasaCity('Warangal', 17.9689, 79.5941, state: 'Telangana'),
  RasaCity('Thiruvananthapuram', 8.5241, 76.9366, state: 'Kerala'),
  RasaCity('Kochi', 9.9312, 76.2673, state: 'Kerala'),
  RasaCity('Kozhikode', 11.2588, 75.7804, state: 'Kerala'),
  RasaCity('Thrissur', 10.5276, 76.2144, state: 'Kerala'),
  RasaCity('Bhavnagar', 21.7645, 72.1519, state: 'Gujarat'),
  RasaCity('Jamnagar', 22.4707, 70.0577, state: 'Gujarat'),
  RasaCity('Gandhinagar', 23.2156, 72.6369, state: 'Gujarat'),
  RasaCity('Dehradun', 30.3165, 78.0322, state: 'Uttarakhand'),
  RasaCity('Haridwar', 29.9457, 78.1642, state: 'Uttarakhand'),
  RasaCity('Rishikesh', 30.0869, 78.2676, state: 'Uttarakhand'),
  RasaCity('Asansol', 23.6739, 86.9524, state: 'West Bengal'),
  RasaCity('Durgapur', 23.5204, 87.3119, state: 'West Bengal'),
  RasaCity('Siliguri', 26.7271, 88.3953, state: 'West Bengal'),
  RasaCity('Gaya', 24.7914, 85.0002, state: 'Bihar'),
  RasaCity('Muzaffarpur', 26.1209, 85.3647, state: 'Bihar'),
  RasaCity('Bhagalpur', 25.2425, 86.9842, state: 'Bihar'),
  RasaCity('Rohtak', 28.8955, 76.6066, state: 'Haryana'),
  RasaCity('Panipat', 29.3909, 76.9635, state: 'Haryana'),
  RasaCity('Karnal', 29.6857, 76.9905, state: 'Haryana'),
  RasaCity('Ambala', 30.3782, 76.7767, state: 'Haryana'),
  RasaCity('Hisar', 29.1492, 75.7217, state: 'Haryana'),
  RasaCity('Shimla', 31.1048, 77.1734, state: 'Himachal Pradesh'),
  RasaCity('Manali', 32.2432, 77.1892, state: 'Himachal Pradesh'),
  RasaCity('Panaji', 15.4909, 73.8278, state: 'Goa'),
  RasaCity('Puducherry', 11.9416, 79.8083, state: 'Puducherry'),
  RasaCity('Shillong', 25.5788, 91.8933, state: 'Meghalaya'),
  RasaCity('Imphal', 24.817, 93.9368, state: 'Manipur'),
  RasaCity('Agartala', 23.8315, 91.2868, state: 'Tripura'),
  RasaCity('Aizawl', 23.7271, 92.7176, state: 'Mizoram'),
  RasaCity('Kohima', 25.6751, 94.1086, state: 'Nagaland'),
  RasaCity('Itanagar', 27.0844, 93.6053, state: 'Arunachal Pradesh'),
  RasaCity('Gangtok', 27.3389, 88.6065, state: 'Sikkim'),
  RasaCity('Leh', 34.1526, 77.5771, state: 'Ladakh'),
  RasaCity(
    'Port Blair',
    11.6234,
    92.7265,
    state: 'Andaman and Nicobar Islands',
  ),
];

const kPopularCityCount = 12;

List<RasaCity> get kLiveCities => kRasaCities.where((c) => c.live).toList();

RasaCity? cityNamed(String name) {
  for (final c in kRasaCities) {
    if (c.name == name) return c;
  }
  return null;
}

/// Within this distance of a live city we trust the user's GPS for distances.
const double kCoverageKm = 120;

enum LocationSource { gps, manual }

/// Where the user is browsing from. Every feed (spas, rooms, parties) uses it.
class UserLocation extends Equatable {
  const UserLocation({
    required this.city,
    required this.lat,
    required this.lng,
    required this.source,
    this.outsideCoverage = false,
  });

  final String city;
  final double lat;
  final double lng;
  final LocationSource source;

  /// GPS put the user far from every live city — we show the nearest one.
  final bool outsideCoverage;

  /// A real GPS spot inside coverage. The words on screen ("Near you ·
  /// Indore") come from `locationLabel` in the presentation layer.
  bool get isGps => source == LocationSource.gps && !outsideCoverage;

  factory UserLocation.ofCity(RasaCity c) => UserLocation(
    city: c.name,
    lat: c.lat,
    lng: c.lng,
    source: LocationSource.manual,
  );

  /// Snap a GPS fix to the nearest live city; keep the exact point when the
  /// user is actually inside coverage (accurate "1.8 km away" distances).
  factory UserLocation.fromGps(double lat, double lng) {
    RasaCity? best;
    var bestKm = double.infinity;
    for (final c in kLiveCities) {
      final km = haversineKm(lat, lng, c.lat, c.lng);
      if (km < bestKm) {
        bestKm = km;
        best = c;
      }
    }
    final city = best ?? kLiveCities.first;
    final inside = bestKm <= kCoverageKm;
    return UserLocation(
      city: city.name,
      lat: inside ? lat : city.lat,
      lng: inside ? lng : city.lng,
      source: LocationSource.gps,
      outsideCoverage: !inside,
    );
  }

  @override
  List<Object?> get props => [city, lat, lng, source, outsideCoverage];
}

double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) *
          math.cos(rad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  return 2 * r * math.asin(math.sqrt(a));
}
