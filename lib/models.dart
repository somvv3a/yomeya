import 'package:flutter/material.dart';

class Trade {
  final String name;
  final IconData icon;
  const Trade(this.name, this.icon);
}

const trades = <Trade>[
  Trade('سباك', Icons.plumbing_rounded),
  Trade('كهربائي', Icons.electrical_services_rounded),
  Trade('نقاش', Icons.format_paint_rounded),
  Trade('نجار', Icons.carpenter_rounded),
  Trade('عامل', Icons.engineering_rounded),
  Trade('تحميل وتنزيل', Icons.local_shipping_rounded),
  Trade('تنظيف', Icons.cleaning_services_rounded),
  Trade('تكييف وتبريد', Icons.ac_unit_rounded),
  Trade('محارة وأسمنت', Icons.foundation_rounded),
  Trade('حداد', Icons.hardware_rounded),
  Trade('جناين وزراعة', Icons.grass_rounded),
  Trade('سواق', Icons.directions_car_rounded),
];

IconData tradeIcon(String name) {
  for (final t in trades) {
    if (t.name == name) return t.icon;
  }
  return Icons.handyman_rounded;
}

class Profile {
  final String id;
  final String fullName;
  final String? phone;
  final String? governorate;
  final String? area;
  final int ratingSum;
  final int ratingCount;
  final int jobsDone;

  const Profile({
    required this.id,
    required this.fullName,
    this.phone,
    this.governorate,
    this.area,
    this.ratingSum = 0,
    this.ratingCount = 0,
    this.jobsDone = 0,
  });

  double get rating => ratingCount == 0 ? 0 : ratingSum / ratingCount;

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'] as String,
        fullName: (j['full_name'] as String?)?.trim().isNotEmpty == true
            ? (j['full_name'] as String).trim()
            : 'مستخدم يومية',
        phone: j['phone'] as String?,
        governorate: j['governorate'] as String?,
        area: j['area'] as String?,
        ratingSum: (j['rating_sum'] as num?)?.toInt() ?? 0,
        ratingCount: (j['rating_count'] as num?)?.toInt() ?? 0,
        jobsDone: (j['jobs_done'] as num?)?.toInt() ?? 0,
      );
}

class Job {
  final String id;
  final String employerId;
  final String trade;
  final String? title;
  final String? description;
  final String governorate;
  final String area;
  final double? lat;
  final double? lng;
  final DateTime workDate;
  final int payAmount;
  final String payUnit;
  final int workersNeeded;
  final String? contactPhone;
  final String status;
  final bool isExample;
  final DateTime createdAt;
  final Profile? employer;
  final double? distanceKm;

  const Job({
    required this.id,
    required this.employerId,
    required this.trade,
    this.title,
    this.description,
    required this.governorate,
    required this.area,
    this.lat,
    this.lng,
    required this.workDate,
    required this.payAmount,
    this.payUnit = 'day',
    this.workersNeeded = 1,
    this.contactPhone,
    this.status = 'open',
    this.isExample = false,
    required this.createdAt,
    this.employer,
    this.distanceKm,
  });

  factory Job.fromJson(Map<String, dynamic> j) => Job(
        id: j['id'] as String,
        employerId: j['employer_id'] as String,
        trade: j['trade'] as String,
        title: j['title'] as String?,
        description: j['description'] as String?,
        governorate: j['governorate'] as String? ?? '',
        area: j['area'] as String? ?? '',
        lat: (j['lat'] as num?)?.toDouble(),
        lng: (j['lng'] as num?)?.toDouble(),
        workDate: DateTime.parse(j['work_date'] as String),
        payAmount: (j['pay_amount'] as num).toInt(),
        payUnit: j['pay_unit'] as String? ?? 'day',
        workersNeeded: (j['workers_needed'] as num?)?.toInt() ?? 1,
        contactPhone: j['contact_phone'] as String?,
        status: j['status'] as String? ?? 'open',
        isExample: j['is_example'] as bool? ?? false,
        createdAt: DateTime.tryParse(j['created_at'] as String? ?? '') ??
            DateTime.now(),
        employer: j['employer'] is Map<String, dynamic>
            ? Profile.fromJson(j['employer'] as Map<String, dynamic>)
            : null,
      );

  String get displayTitle =>
      (title != null && title!.trim().isNotEmpty)
          ? title!.trim()
          : 'مطلوب $trade في $area';

  String get payLabel =>
      '$payAmount ج.م${payUnit == 'day' ? ' / اليوم' : ' للشغلانة'}';

  String get dateLabel => arabicDay(workDate);

  bool get isToday {
    final now = DateTime.now();
    return workDate.year == now.year &&
        workDate.month == now.month &&
        workDate.day == now.day;
  }

  Job withDistance(double? km) => Job(
        id: id,
        employerId: employerId,
        trade: trade,
        title: title,
        description: description,
        governorate: governorate,
        area: area,
        lat: lat,
        lng: lng,
        workDate: workDate,
        payAmount: payAmount,
        payUnit: payUnit,
        workersNeeded: workersNeeded,
        contactPhone: contactPhone,
        status: status,
        isExample: isExample,
        createdAt: createdAt,
        employer: employer,
        distanceKm: km,
      );
}

class Application {
  final String id;
  final String jobId;
  final String workerId;
  final String status;
  final DateTime createdAt;
  final Profile? worker;

  const Application({
    required this.id,
    required this.jobId,
    required this.workerId,
    required this.status,
    required this.createdAt,
    this.worker,
  });

  factory Application.fromJson(Map<String, dynamic> j) => Application(
        id: j['id'] as String,
        jobId: j['job_id'] as String,
        workerId: j['worker_id'] as String,
        status: j['status'] as String? ?? 'ready',
        createdAt: DateTime.tryParse(j['created_at'] as String? ?? '') ??
            DateTime.now(),
        worker: j['worker'] is Map<String, dynamic>
            ? Profile.fromJson(j['worker'] as Map<String, dynamic>)
            : null,
      );

  String get statusLabel => switch (status) {
        'accepted' => 'اتقبلت',
        'declined' => 'اترفضت',
        'withdrawn' => 'اتسحبت',
        _ => 'أنا جاهز',
      };
}

class Rating {
  final String id;
  final String jobId;
  final String raterId;
  final String rateeId;
  final int stars;
  final String? comment;
  final DateTime createdAt;
  final Profile? rater;

  const Rating({
    required this.id,
    required this.jobId,
    required this.raterId,
    required this.rateeId,
    required this.stars,
    this.comment,
    required this.createdAt,
    this.rater,
  });

  factory Rating.fromJson(Map<String, dynamic> j) => Rating(
        id: j['id'] as String,
        jobId: j['job_id'] as String,
        raterId: j['rater_id'] as String,
        rateeId: j['ratee_id'] as String,
        stars: (j['stars'] as num).toInt(),
        comment: j['comment'] as String?,
        createdAt: DateTime.tryParse(j['created_at'] as String? ?? '') ??
            DateTime.now(),
        rater: j['rater'] is Map<String, dynamic>
            ? Profile.fromJson(j['rater'] as Map<String, dynamic>)
            : null,
      );
}

const _weekdays = [
  'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'
];
const _months = [
  'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس',
  'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
];

String arabicDay(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(d.year, d.month, d.day);
  final diff = day.difference(today).inDays;
  if (diff == 0) return 'النهاردة';
  if (diff == 1) return 'بكرة';
  if (diff == 2) return 'بعد بكرة';
  if (diff == -1) return 'امبارح';
  return '${_weekdays[day.weekday - 1]} ${day.day} ${_months[day.month - 1]}';
}

String arabicDateShort(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'لسه دلوقتي';
  if (diff.inMinutes < 60) return 'قبل ${diff.inMinutes} دقيقة';
  if (diff.inHours < 24) {
    final h = diff.inHours;
    return h == 1 ? 'قبل ساعة' : h == 2 ? 'قبل ساعتين' : 'قبل $h ساعات';
  }
  if (diff.inDays < 30) {
    final d2 = diff.inDays;
    return d2 == 1 ? 'قبل يوم' : d2 == 2 ? 'قبل يومين' : 'قبل $d2 أيام';
  }
  return arabicDateShort(d);
}

/// Arabic plural for 1 / 2 / 3-10 / 11+ counts.
String arabicCount(int n, String one, String two, String few, String many) {
  if (n == 1) return one;
  if (n == 2) return two;
  if (n >= 3 && n <= 10) return '$n $few';
  return '$n $many';
}

class MyApplication {
  final Application application;
  final Job job;
  const MyApplication({required this.application, required this.job});
}
