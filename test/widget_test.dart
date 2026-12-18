import 'package:flutter_test/flutter_test.dart';
import 'package:yomeya/geo.dart';
import 'package:yomeya/models.dart';

void main() {
  test('haversine gives a sane distance between Banha and Cairo', () {
    final km = distanceKm(30.4659, 31.1848, 30.0444, 31.2357);
    expect(km, greaterThan(40));
    expect(km, lessThan(60));
  });

  test('pay label reads in Arabic', () {
    final job = Job(
      id: 'x',
      employerId: 'y',
      trade: 'سباك',
      governorate: 'القليوبية',
      area: 'بنها',
      workDate: DateTime.now(),
      payAmount: 450,
      createdAt: DateTime.now(),
    );
    expect(job.payLabel, '450 ج.م / اليوم');
    expect(job.displayTitle, 'مطلوب سباك في بنها');
    expect(job.dateLabel, 'النهاردة');
  });
}
