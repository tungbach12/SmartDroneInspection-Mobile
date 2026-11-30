import 'dart:math' as math;

enum AirspaceClassification { noFlyZone, restrictedZone, clearZone }

class AirspaceZoneSpec {
  const AirspaceZoneSpec({
    required this.code,
    required this.name,
    required this.region,
    required this.zoneType,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
  });

  final String code;
  final String name;
  final String region;
  final AirspaceClassification zoneType;
  final double latitude;
  final double longitude;
  final double radiusMeters;
}

class AirspaceZoneMatch {
  const AirspaceZoneMatch({required this.zone, required this.distanceMeters});

  final AirspaceZoneSpec zone;
  final int distanceMeters;
}

class AirspaceEvaluationResult {
  const AirspaceEvaluationResult({
    required this.classification,
    required this.matchingZones,
  });

  final AirspaceClassification classification;
  final List<AirspaceZoneMatch> matchingZones;

  AirspaceZoneMatch? get primaryMatch =>
      matchingZones.isEmpty ? null : matchingZones.first;

  bool get isNoFly => classification == AirspaceClassification.noFlyZone;
  bool get isRestricted =>
      classification == AirspaceClassification.restrictedZone;
}

const List<AirspaceZoneSpec> vietnamAirspaceZones = [
  AirspaceZoneSpec(
    code: 'VN-NFZ-SGN-TSN-CORE',
    name: 'Cảng HKQT Tân Sơn Nhất — Vùng Cấm Bay Tuyệt Đối',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 10.8188,
    longitude: 106.6519,
    radiusMeters: 3500,
  ),
  AirspaceZoneSpec(
    code: 'VN-RES-SGN-TSN-CTR',
    name: 'Vùng Kiểm Soát Tiếp Cận Tân Sơn Nhất (CTR)',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.restrictedZone,
    latitude: 10.8188,
    longitude: 106.6519,
    radiusMeters: 8000,
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-SGN-GOV-CORE',
    name: 'Khu Trung Tâm Hành Chính - Dinh Độc Lập & Quân Khu 7',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 10.7769,
    longitude: 106.6953,
    radiusMeters: 1100,
  ),
  AirspaceZoneSpec(
    code: 'VN-RES-SGN-SAIGON-RIVER',
    name: 'Hành Lang An Toàn Hàng Không & Cầu Trọng Điểm Sông Sài Gòn',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.restrictedZone,
    latitude: 10.7789,
    longitude: 106.7082,
    radiusMeters: 2200,
  ),
  AirspaceZoneSpec(
    code: 'VN-RES-SGN-CATLAI-500KV',
    name: 'Hành Lang Bảo Vệ Lưới Điện Cao Thế 500kV & Cảng Cát Lái',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.restrictedZone,
    latitude: 10.7615,
    longitude: 106.7754,
    radiusMeters: 1800,
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-HAN-BADINH',
    name: 'Khu Vực Cấm Bay Đặc Biệt Ba Đình - Trung Tâm Chính Trị Quốc Gia',
    region: 'Hà Nội',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 21.0369,
    longitude: 105.8342,
    radiusMeters: 2500,
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-HAN-NOIBAI-CORE',
    name: 'Cảng HKQT Nội Bài — Vùng Cấm Bay Tuyệt Đối',
    region: 'Hà Nội',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 21.2187,
    longitude: 105.8042,
    radiusMeters: 4000,
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-DAD-AIRPORT-CORE',
    name: 'Cảng HKQT Đà Nẵng & Khu Quân Sự Sư Đoàn 372',
    region: 'Đà Nẵng',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 16.0539,
    longitude: 108.1994,
    radiusMeters: 3500,
  ),
];

const double _earthRadiusMeters = 6371000;

double haversineDistanceMeters(
  double lat1,
  double lon1,
  double lat2,
  double lon2,
) {
  double toRad(double deg) => deg * math.pi / 180;
  final dLat = toRad(lat2 - lat1);
  final dLon = toRad(lon2 - lon1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(toRad(lat1)) *
          math.cos(toRad(lat2)) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return _earthRadiusMeters * c;
}

AirspaceEvaluationResult? evaluateAirspace(
  double? latitude,
  double? longitude,
) {
  if (latitude == null ||
      longitude == null ||
      latitude.isNaN ||
      longitude.isNaN) {
    return null;
  }
  final matches = <AirspaceZoneMatch>[];
  for (final zone in vietnamAirspaceZones) {
    final dist = haversineDistanceMeters(
      latitude,
      longitude,
      zone.latitude,
      zone.longitude,
    ).round();
    if (dist <= zone.radiusMeters) {
      matches.add(AirspaceZoneMatch(zone: zone, distanceMeters: dist));
    }
  }
  matches.sort((a, b) {
    final rankA = a.zone.zoneType == AirspaceClassification.noFlyZone ? 0 : 1;
    final rankB = b.zone.zoneType == AirspaceClassification.noFlyZone ? 0 : 1;
    if (rankA != rankB) return rankA.compareTo(rankB);
    return a.distanceMeters.compareTo(b.distanceMeters);
  });

  final inNoFly = matches.any(
    (m) => m.zone.zoneType == AirspaceClassification.noFlyZone,
  );
  final classification = inNoFly
      ? AirspaceClassification.noFlyZone
      : matches.isNotEmpty
      ? AirspaceClassification.restrictedZone
      : AirspaceClassification.clearZone;

  return AirspaceEvaluationResult(
    classification: classification,
    matchingZones: matches,
  );
}
