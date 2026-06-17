import 'package:latlong2/latlong.dart';

class GeometryUtils {
  /// Returns true if the segments of the polygon intersect each other.
  static bool isSelfIntersecting(List<LatLng> points) {
    if (points.length < 4) return false;

    final int n = points.length;
    // Build segment list
    final List<Segment> segments = [];
    for (int i = 0; i < n; i++) {
      segments.add(Segment(points[i], points[(i + 1) % n]));
    }

    // Compare all pairs of segments
    for (int i = 0; i < segments.length; i++) {
      for (int j = i + 2; j < segments.length; j++) {
        // Skip adjacent segments (e.g. first and last segment are adjacent)
        if (i == 0 && j == segments.length - 1) continue;

        if (_intersect(segments[i], segments[j])) {
          return true;
        }
      }
    }
    return false;
  }

  static bool _intersect(Segment s1, Segment s2) {
    final p1 = s1.p1;
    final q1 = s1.p2;
    final p2 = s2.p1;
    final q2 = s2.p2;

    // Find the 4 orientations required for orientation checks
    final int o1 = _orientation(p1, q1, p2);
    final int o2 = _orientation(p1, q1, q2);
    final int o3 = _orientation(p2, q2, p1);
    final int o4 = _orientation(p2, q2, q1);

    // General case
    if (o1 != o2 && o3 != o4) {
      return true;
    }

    // Special cases
    // p1, q1 and p2 are collinear and p2 lies on segment p1q1
    if (o1 == 0 && _onSegment(p1, p2, q1)) return true;

    // p1, q1 and q2 are collinear and q2 lies on segment p1q1
    if (o2 == 0 && _onSegment(p1, q2, q1)) return true;

    // p2, q2 and p1 are collinear and p1 lies on segment p2q2
    if (o3 == 0 && _onSegment(p2, p1, q2)) return true;

    // p2, q2 and q1 are collinear and q1 lies on segment p2q2
    if (o4 == 0 && _onSegment(p2, q1, q2)) return true;

    return false;
  }

  // To find orientation of ordered triplet (p, q, r).
  // 0 --> p, q and r are collinear
  // 1 --> Clockwise
  // 2 --> Counterclockwise
  static int _orientation(LatLng p, LatLng q, LatLng r) {
    final double val = (q.longitude - p.longitude) * (r.latitude - q.latitude) -
        (q.latitude - p.latitude) * (r.longitude - q.longitude);

    if (val.abs() < 1e-12) return 0; // Collinear
    return (val > 0) ? 1 : 2; // Clockwise or Counterclockwise
  }

  // Given three collinear points p, q, r, checks if point q lies on line segment pr
  static bool _onSegment(LatLng p, LatLng q, LatLng r) {
    if (q.latitude <= _max(p.latitude, r.latitude) &&
        q.latitude >= _min(p.latitude, r.latitude) &&
        q.longitude <= _max(p.longitude, r.longitude) &&
        q.longitude >= _min(p.longitude, r.longitude)) {
      return true;
    }
    return false;
  }

  static double _max(double a, double b) => a > b ? a : b;
  static double _min(double a, double b) => a < b ? a : b;
}

class Segment {
  final LatLng p1;
  final LatLng p2;
  Segment(this.p1, this.p2);
}
