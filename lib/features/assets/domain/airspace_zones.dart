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
    this.polygonCoordinates = const [],
  });

  final String code;
  final String name;
  final String region;
  final AirspaceClassification zoneType;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final List<GeoPointDto> polygonCoordinates;

  List<GeoPointDto> resolvePolygon() => polygonCoordinates.length >= 3
      ? polygonCoordinates
      : regularPolygonFromCircle(latitude, longitude, radiusMeters);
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
    polygonCoordinates: [
      GeoPointDto(latitude: 10.827817, longitude: 106.581530),
      GeoPointDto(latitude: 10.866724, longitude: 106.703437),
      GeoPointDto(latitude: 10.809783, longitude: 106.722272),
      GeoPointDto(latitude: 10.770876, longitude: 106.600363),
    ],
  ),
  AirspaceZoneSpec(
    code: 'VN-RES-SGN-TSN-CTR',
    name: 'Vùng Kiểm Soát Tiếp Cận Tân Sơn Nhất (CTR)',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.restrictedZone,
    latitude: 10.8188,
    longitude: 106.6519,
    radiusMeters: 8000,
    polygonCoordinates: [
      GeoPointDto(latitude: 10.828217, longitude: 106.533252),
      GeoPointDto(latitude: 10.894914, longitude: 106.742250),
      GeoPointDto(latitude: 10.809383, longitude: 106.770548),
      GeoPointDto(latitude: 10.742686, longitude: 106.561550),
    ],
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-SGN-GOV-CORE',
    name: 'Khu Trung Tâm Hành Chính - Dinh Độc Lập & Quân Khu 7',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 10.7769,
    longitude: 106.6953,
    radiusMeters: 1100,
    polygonCoordinates: [
      GeoPointDto(latitude: 10.7832, longitude: 106.6936),
      GeoPointDto(latitude: 10.7794, longitude: 106.7008),
      GeoPointDto(latitude: 10.7736, longitude: 106.7002),
      GeoPointDto(latitude: 10.7714, longitude: 106.6948),
      GeoPointDto(latitude: 10.7752, longitude: 106.6882),
      GeoPointDto(latitude: 10.7810, longitude: 106.6894),
    ],
  ),
  AirspaceZoneSpec(
    code: 'VN-RES-SGN-SAIGON-RIVER',
    name: 'Hành Lang An Toàn Hàng Không & Cầu Trọng Điểm Sông Sài Gòn',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.restrictedZone,
    latitude: 10.7789,
    longitude: 106.7082,
    radiusMeters: 2200,
    polygonCoordinates: [
      GeoPointDto(latitude: 10.7915, longitude: 106.7168),
      GeoPointDto(latitude: 10.7898, longitude: 106.7235),
      GeoPointDto(latitude: 10.7826, longitude: 106.7145),
      GeoPointDto(latitude: 10.7720, longitude: 106.7142),
      GeoPointDto(latitude: 10.7638, longitude: 106.7148),
      GeoPointDto(latitude: 10.7632, longitude: 106.7065),
      GeoPointDto(latitude: 10.7735, longitude: 106.7042),
      GeoPointDto(latitude: 10.7830, longitude: 106.7052),
    ],
  ),
  AirspaceZoneSpec(
    code: 'VN-RES-SGN-CATLAI-500KV',
    name: 'Hành Lang Bảo Vệ Lưới Điện Cao Thế 500kV & Cảng Cát Lái',
    region: 'TP. Hồ Chí Minh',
    zoneType: AirspaceClassification.restrictedZone,
    latitude: 10.7615,
    longitude: 106.7754,
    radiusMeters: 1800,
    polygonCoordinates: [
      GeoPointDto(latitude: 10.7685, longitude: 106.7625),
      GeoPointDto(latitude: 10.7742, longitude: 106.7918),
      GeoPointDto(latitude: 10.7618, longitude: 106.7945),
      GeoPointDto(latitude: 10.7545, longitude: 106.7652),
    ],
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-HAN-BADINH',
    name: 'Khu Vực Cấm Bay Đặc Biệt Ba Đình - Trung Tâm Chính Trị Quốc Gia',
    region: 'Hà Nội',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 21.0369,
    longitude: 105.8342,
    radiusMeters: 2500,
    polygonCoordinates: [
      GeoPointDto(latitude: 21.0455, longitude: 105.8260),
      GeoPointDto(latitude: 21.0468, longitude: 105.8385),
      GeoPointDto(latitude: 21.0385, longitude: 105.8442),
      GeoPointDto(latitude: 21.0288, longitude: 105.8425),
      GeoPointDto(latitude: 21.0278, longitude: 105.8275),
      GeoPointDto(latitude: 21.0365, longitude: 105.8228),
    ],
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-HAN-NOIBAI-CORE',
    name: 'Cảng HKQT Nội Bài — Vùng Cấm Bay Tuyệt Đối',
    region: 'Hà Nội',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 21.2187,
    longitude: 105.8042,
    radiusMeters: 4000,
    polygonCoordinates: [
      GeoPointDto(latitude: 21.2614, longitude: 105.7490),
      GeoPointDto(latitude: 21.2183, longitude: 105.8758),
      GeoPointDto(latitude: 21.1760, longitude: 105.8594),
      GeoPointDto(latitude: 21.2191, longitude: 105.7326),
    ],
  ),
  AirspaceZoneSpec(
    code: 'VN-NFZ-DAD-AIRPORT-CORE',
    name: 'Cảng HKQT Đà Nẵng & Khu Quân Sự Sư Đoàn 372',
    region: 'Đà Nẵng',
    zoneType: AirspaceClassification.noFlyZone,
    latitude: 16.0539,
    longitude: 108.1994,
    radiusMeters: 3500,
    polygonCoordinates: [
      GeoPointDto(latitude: 16.0901, longitude: 108.1792),
      GeoPointDto(latitude: 16.0930, longitude: 108.2127),
      GeoPointDto(latitude: 16.0177, longitude: 108.2196),
      GeoPointDto(latitude: 16.0148, longitude: 108.1861),
    ],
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
    final zonePoly = zone.resolvePolygon();
    final inside = zonePoly.length >= 3
        ? isPointInPolygon(zonePoly, latitude, longitude)
        : haversineDistanceMeters(
                latitude,
                longitude,
                zone.latitude,
                zone.longitude,
              ) <=
              zone.radiusMeters;
    if (inside) {
      matches.add(AirspaceZoneMatch(zone: zone, distanceMeters: 0));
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

class GeoPointDto {
  const GeoPointDto({required this.latitude, required this.longitude});

  factory GeoPointDto.fromJson(Map<String, dynamic> json) {
    return GeoPointDto(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  final double latitude;
  final double longitude;

  Map<String, dynamic> toJson() => {
    'latitude': double.parse(latitude.toStringAsFixed(6)),
    'longitude': double.parse(longitude.toStringAsFixed(6)),
  };
}

class PolygonMetricsResult {
  const PolygonMetricsResult({
    required this.centroidLatitude,
    required this.centroidLongitude,
    required this.areaSquareMeters,
  });

  final double centroidLatitude;
  final double centroidLongitude;
  final double areaSquareMeters;
}

List<GeoPointDto> regularPolygonFromCircle(
  double centerLat,
  double centerLon,
  double radiusMeters, {
  int sides = 16,
}) {
  if (radiusMeters <= 0) return const [];
  final n = sides < 3 ? 3 : sides;
  final cosLat = math.max(1e-6, math.cos(centerLat * math.pi / 180));
  return List.generate(n, (i) {
    final angle = i * 2 * math.pi / n;
    final dLat =
        (radiusMeters / _earthRadiusMeters) * math.cos(angle) * 180 / math.pi;
    final dLon =
        (radiusMeters / (_earthRadiusMeters * cosLat)) *
        math.sin(angle) *
        180 /
        math.pi;
    return GeoPointDto(latitude: centerLat + dLat, longitude: centerLon + dLon);
  });
}

(double, double) _projectPlanar(
  double lat,
  double lon,
  double originLat,
  double originLon,
) {
  final cosOrigin = math.max(1e-6, math.cos(originLat * math.pi / 180));
  final x = (lon - originLon) * math.pi / 180 * _earthRadiusMeters * cosOrigin;
  final y = (lat - originLat) * math.pi / 180 * _earthRadiusMeters;
  return (x, y);
}

bool isPointInPolygon(List<GeoPointDto> polygon, double lat, double lon) {
  if (polygon.length < 3) return false;
  final origin = polygon.first;
  final pts = polygon
      .map(
        (p) => _projectPlanar(
          p.latitude,
          p.longitude,
          origin.latitude,
          origin.longitude,
        ),
      )
      .toList();
  final (px, py) = _projectPlanar(lat, lon, origin.latitude, origin.longitude);
  var inside = false;
  for (var i = 0, j = pts.length - 1; i < pts.length; j = i++) {
    final (ax, ay) = pts[j];
    final (bx, by) = pts[i];
    if (((by > py) != (ay > py)) &&
        (px <
            (ax - bx) * (py - by) / ((ay - by) == 0 ? 1e-12 : (ay - by)) +
                bx)) {
      inside = !inside;
    }
  }
  return inside;
}

bool doPolygonsIntersect(List<GeoPointDto> polyA, List<GeoPointDto> polyB) {
  if (polyA.length < 3 || polyB.length < 3) {
    return false;
  }
  if (polyA.any((p) => isPointInPolygon(polyB, p.latitude, p.longitude))) {
    return true;
  }
  if (polyB.any((p) => isPointInPolygon(polyA, p.latitude, p.longitude))) {
    return true;
  }
  final origin = polyA.first;
  final pA = polyA
      .map(
        (p) => _projectPlanar(
          p.latitude,
          p.longitude,
          origin.latitude,
          origin.longitude,
        ),
      )
      .toList();
  final pB = polyB
      .map(
        (p) => _projectPlanar(
          p.latitude,
          p.longitude,
          origin.latitude,
          origin.longitude,
        ),
      )
      .toList();
  double cross((double, double) o, (double, double) a, (double, double) b) =>
      (a.$1 - o.$1) * (b.$2 - o.$2) - (a.$2 - o.$2) * (b.$1 - o.$1);
  for (var i = 0; i < pA.length; i++) {
    final a1 = pA[i];
    final a2 = pA[(i + 1) % pA.length];
    for (var j = 0; j < pB.length; j++) {
      final b1 = pB[j];
      final b2 = pB[(j + 1) % pB.length];
      final d1 = cross(b1, b2, a1);
      final d2 = cross(b1, b2, a2);
      final d3 = cross(a1, a2, b1);
      final d4 = cross(a1, a2, b2);
      if (((d1 > 1e-6 && d2 < -1e-6) || (d1 < -1e-6 && d2 > 1e-6)) &&
          ((d3 > 1e-6 && d4 < -1e-6) || (d3 < -1e-6 && d4 > 1e-6))) {
        return true;
      }
    }
  }
  return false;
}

PolygonMetricsResult? computePolygonCentroidAndArea(List<GeoPointDto> polygon) {
  if (polygon.length < 3) return null;
  final originLat =
      polygon.fold<double>(0, (s, p) => s + p.latitude) / polygon.length;
  final originLon =
      polygon.fold<double>(0, (s, p) => s + p.longitude) / polygon.length;
  final pts = polygon
      .map((p) => _projectPlanar(p.latitude, p.longitude, originLat, originLon))
      .toList();
  var signedArea2 = 0.0;
  var cx = 0.0;
  var cy = 0.0;
  for (var i = 0; i < pts.length; i++) {
    final p0 = pts[i];
    final p1 = pts[(i + 1) % pts.length];
    final c = p0.$1 * p1.$2 - p1.$1 * p0.$2;
    signedArea2 += c;
    cx += (p0.$1 + p1.$1) * c;
    cy += (p0.$2 + p1.$2) * c;
  }
  final area = signedArea2.abs() * 0.5;
  if (signedArea2.abs() <= 1e-6) {
    return PolygonMetricsResult(
      centroidLatitude: double.parse(originLat.toStringAsFixed(6)),
      centroidLongitude: double.parse(originLon.toStringAsFixed(6)),
      areaSquareMeters: double.parse(area.toStringAsFixed(2)),
    );
  }
  final fx = cx / (3 * signedArea2);
  final fy = cy / (3 * signedArea2);
  final cosOrigin = math.max(1e-6, math.cos(originLat * math.pi / 180));
  return PolygonMetricsResult(
    centroidLatitude: double.parse(
      (originLat + fy / _earthRadiusMeters * 180 / math.pi).toStringAsFixed(6),
    ),
    centroidLongitude: double.parse(
      (originLon + fx / (_earthRadiusMeters * cosOrigin) * 180 / math.pi)
          .toStringAsFixed(6),
    ),
    areaSquareMeters: double.parse(area.toStringAsFixed(2)),
  );
}

AirspaceEvaluationResult? evaluateAirspacePolygon(List<GeoPointDto> polygon) {
  final metrics = computePolygonCentroidAndArea(polygon);
  if (metrics == null) return null;
  final matches = <AirspaceZoneMatch>[];
  for (final zone in vietnamAirspaceZones) {
    final zonePoly = zone.resolvePolygon();
    if (doPolygonsIntersect(zonePoly, polygon)) {
      matches.add(AirspaceZoneMatch(zone: zone, distanceMeters: 0));
    }
  }
  matches.sort((a, b) {
    final rankA = a.zone.zoneType == AirspaceClassification.noFlyZone ? 0 : 1;
    final rankB = b.zone.zoneType == AirspaceClassification.noFlyZone ? 0 : 1;
    return rankA.compareTo(rankB);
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

AirspaceClassification parseAirspaceClassification(String? raw) {
  return switch (raw?.toUpperCase()) {
    'NO_FLY_ZONE' => AirspaceClassification.noFlyZone,
    'RESTRICTED_ZONE' => AirspaceClassification.restrictedZone,
    _ => AirspaceClassification.clearZone,
  };
}

AirspaceEvaluationResult parseAirspaceEvaluationJson(
  Map<String, dynamic> json,
) {
  final classification = parseAirspaceClassification(
    json['classification'] as String?,
  );
  final rawMatches = json['matchingZones'];
  final matches = <AirspaceZoneMatch>[];
  if (rawMatches is List) {
    for (final item in rawMatches.whereType<Map>()) {
      final map = Map<String, dynamic>.from(item);
      final polyRaw = map['polygonCoordinates'];
      final poly = polyRaw is List
          ? polyRaw
                .whereType<Map>()
                .map((e) => GeoPointDto.fromJson(Map<String, dynamic>.from(e)))
                .toList()
          : const <GeoPointDto>[];
      matches.add(
        AirspaceZoneMatch(
          zone: AirspaceZoneSpec(
            code: (map['code'] as String?) ?? '',
            name: (map['name'] as String?) ?? '',
            region: (map['region'] as String?) ?? '',
            zoneType: parseAirspaceClassification(map['zoneType'] as String?),
            latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
            longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
            radiusMeters: (map['radiusMeters'] as num?)?.toDouble() ?? 0.0,
            polygonCoordinates: poly,
          ),
          distanceMeters: (map['distanceMeters'] as num?)?.round() ?? 0,
        ),
      );
    }
  }
  return AirspaceEvaluationResult(
    classification: classification,
    matchingZones: matches,
  );
}
