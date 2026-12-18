import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'api.dart';
import 'geo.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  final Api api = Api.instance;

  Profile? me;
  bool booting = true;
  bool busy = false;
  String? authError;

  String governorate = 'القليوبية';
  String area = 'بنها';
  double? lat;
  double? lng;
  bool locating = false;
  bool locationDenied = false;

  List<Job> jobs = [];
  bool jobsLoading = false;
  String? jobsError;
  String tradeFilter = 'الكل';
  int dateFilter = 0; // 0 = النهاردة, 1 = بكرة, 2 = كل الأيام

  List<Job> myJobs = [];
  bool myJobsLoading = false;
  String? myJobsError;

  final Set<String> hiddenJobIds = {};
  final Map<String, int> applicantCounts = {};
  final Set<String> ratedKeys = {};

  void notify() => notifyListeners();

  // ------------------------------------------------------------------- boot

  Future<void> boot() async {
    final restored = await api.restoreSession();
    if (restored) {
      final id = await api.currentUserId();
      if (id != null) {
        me = await _fetchProfile(id);
        governorate = me?.governorate ?? governorate;
        area = me?.area ?? area;
      }
    }
    booting = false;
    notifyListeners();
    unawaited(loadJobs());
    unawaited(locate());
  }

  Future<Profile?> _fetchProfile(String id) async {
    try {
      final rows = await api.select('profiles', {
        'select': '*',
        'id': 'eq.$id',
        'limit': '1',
      });
      if (rows.isEmpty) return null;
      return Profile.fromJson(rows.first);
    } catch (_) {
      return null;
    }
  }

  Future<void> refreshMe() async {
    if (me == null) return;
    final p = await _fetchProfile(me!.id);
    if (p != null) {
      me = p;
      notifyListeners();
    }
  }

  // ------------------------------------------------------------------- auth

  Future<bool> signIn(String email, String password) async {
    busy = true;
    authError = null;
    notifyListeners();
    try {
      final user = await api.signIn(email, password);
      final id = user['id'] as String?;
      if (id != null) me = await _fetchProfile(id);
      if (me != null) {
        governorate = me!.governorate ?? governorate;
        area = me!.area ?? area;
      }
      busy = false;
      notifyListeners();
      unawaited(loadJobs());
      unawaited(locate());
      return me != null;
    } on ApiException catch (e) {
      authError = e.message;
      busy = false;
      notifyListeners();
      return false;
    } catch (_) {
      authError = 'مش عارفين ندخلك دلوقتي، جرب تاني';
      busy = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> signUp({
    required String name,
    required String phone,
    required String email,
    required String password,
    required String gov,
    required String areaName,
  }) async {
    busy = true;
    authError = null;
    notifyListeners();
    try {
      final user = await api.signUp(email, password, {
        'full_name': name.trim(),
        'phone': phone.trim(),
        'governorate': gov,
        'area': areaName.trim(),
      });
      var id = user['id'] as String?;
      if (api.isSignedIn) {
        id = await api.currentUserId() ?? id;
      }
      if (id != null) {
        // The database trigger creates the profile row; wait for it briefly.
        for (var i = 0; i < 5 && me == null; i++) {
          me = await _fetchProfile(id);
          if (me == null) await Future.delayed(const Duration(milliseconds: 400));
        }
      }
      governorate = gov;
      area = areaName;
      busy = false;
      notifyListeners();
      unawaited(loadJobs());
      unawaited(locate());
      return me != null;
    } on ApiException catch (e) {
      authError = e.message;
      busy = false;
      notifyListeners();
      return false;
    } catch (_) {
      authError = 'مش عارفين نعمل الحساب دلوقتي، جرب تاني';
      busy = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> signOut() async {
    await api.signOut();
    me = null;
    jobs = [];
    myJobs = [];
    notifyListeners();
  }

  Future<bool> updateProfile(Map<String, dynamic> patch) async {
    if (me == null) return false;
    try {
      await api.update('profiles', {'id': 'eq.${me!.id}'}, patch);
      await refreshMe();
      return true;
    } catch (_) {
      return false;
    }
  }

  // -------------------------------------------------------------- location

  Future<void> locate() async {
    locating = true;
    notifyListeners();
    final done = Completer<void>();
    try {
      web.window.navigator.geolocation.getCurrentPosition(
        ((web.GeolocationPosition pos) {
          lat = pos.coords.latitude.toDouble();
          lng = pos.coords.longitude.toDouble();
          locationDenied = false;
          if (!done.isCompleted) done.complete();
        }).toJS,
        ((web.GeolocationPositionError err) {
          locationDenied = true;
          if (!done.isCompleted) done.complete();
        }).toJS,
      );
    } catch (_) {
      locationDenied = true;
      if (!done.isCompleted) done.complete();
    }
    await done.future.timeout(const Duration(seconds: 12), onTimeout: () {
      locationDenied = true;
    });
    locating = false;
    _applyDistances();
    notifyListeners();
  }

  double? get originLat => lat ?? governorateByName(governorate).lat;
  double? get originLng => lng ?? governorateByName(governorate).lng;

  void _applyDistances() {
    final oLat = originLat;
    final oLng = originLng;
    jobs = jobs
        .map((j) => j.withDistance(
            (j.lat != null && j.lng != null && oLat != null && oLng != null)
                ? distanceKm(oLat, oLng, j.lat!, j.lng!)
                : null))
        .toList();
    jobs.sort((a, b) {
      final da = a.distanceKm ?? 9999;
      final db = b.distanceKm ?? 9999;
      return da.compareTo(db);
    });
  }

  void setArea(String gov, String newArea) {
    governorate = gov;
    area = newArea;
    _applyDistances();
    notifyListeners();
  }

  // ------------------------------------------------------------------ feed

  Future<void> loadJobs() async {
    jobsLoading = true;
    jobsError = null;
    notifyListeners();
    try {
      final today = DateTime.now();
      final dateStr =
          '${today.year.toString().padLeft(4, '0')}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
      final rows = await api.select('jobs', {
        'select':
            '*,employer:profiles!jobs_employer_id_fkey(id,full_name,rating_sum,rating_count,jobs_done,phone,area,governorate)',
        'status': 'neq.hidden',
        'work_date': 'gte.$dateStr',
        'order': 'created_at.desc',
        'limit': '80',
      });
      jobs = rows.map(Job.fromJson).toList();
      _applyDistances();
      jobsLoading = false;
      notifyListeners();
    } catch (e) {
      jobsError = e is ApiException ? e.message : 'مش عارفين نجيب الشغلانات دلوقتي';
      jobsLoading = false;
      notifyListeners();
    }
  }

  List<Job> get visibleJobs {
    final list = jobs.where((j) {
      if (hiddenJobIds.contains(j.id)) return false;
      if (j.status == 'done') return false;
      if (tradeFilter != 'الكل' && j.trade != tradeFilter) return false;
      if (dateFilter == 0 && !j.isToday) return false;
      if (dateFilter == 1) {
        final tomorrow = DateTime.now().add(const Duration(days: 1));
        if (!(j.workDate.year == tomorrow.year &&
            j.workDate.month == tomorrow.month &&
            j.workDate.day == tomorrow.day)) {
          return false;
        }
      }
      return true;
    }).toList();
    // Same governorate first, then distance.
    list.sort((a, b) {
      final ga = a.governorate == governorate ? 0 : 1;
      final gb = b.governorate == governorate ? 0 : 1;
      if (ga != gb) return ga.compareTo(gb);
      return (a.distanceKm ?? 9999).compareTo(b.distanceKm ?? 9999);
    });
    return list;
  }

  int get jobsInMyGovernorate =>
      visibleJobs.where((j) => j.governorate == governorate).length;

  // --------------------------------------------------------------- my jobs

  Future<void> loadMyJobs() async {
    if (me == null) return;
    myJobsLoading = true;
    myJobsError = null;
    notifyListeners();
    try {
      final rows = await api.select('jobs', {
        'select': '*,employer:profiles!jobs_employer_id_fkey(id,full_name)',
        'employer_id': 'eq.${me!.id}',
        'order': 'created_at.desc',
        'limit': '60',
      });
      myJobs = rows.map(Job.fromJson).toList();
      myJobsLoading = false;
      notifyListeners();
      unawaited(_loadApplicantCounts());
    } catch (e) {
      myJobsError = e is ApiException ? e.message : 'مش عارفين نجيب شغلك دلوقتي';
      myJobsLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadApplicantCounts() async {
    if (myJobs.isEmpty) return;
    try {
      final ids = myJobs.map((j) => j.id).join(',');
      final rows = await api.select('applications', {
        'select': 'job_id',
        'job_id': 'in.($ids)',
      });
      applicantCounts.clear();
      for (final row in rows) {
        final id = row['job_id'] as String;
        applicantCounts[id] = (applicantCounts[id] ?? 0) + 1;
      }
      notifyListeners();
    } catch (_) {
      // counts are a nice-to-have; the list still works without them
    }
  }

  Future<List<MyApplication>> myApplicationsDetailed() async {
    if (me == null) return [];
    final rows = await api.select('applications', {
      'select': 'id,status,created_at,job_id,worker_id,job:jobs!applications_job_id_fkey(*)',
      'worker_id': 'eq.${me!.id}',
      'order': 'created_at.desc',
      'limit': '40',
    });
    final rated = await api.select('ratings', {
      'select': 'job_id,ratee_id',
      'rater_id': 'eq.${me!.id}',
      'limit': '200',
    });
    ratedKeys
      ..clear()
      ..addAll(rated.map((r) => '${r['job_id']}|${r['ratee_id']}'));
    final out = <MyApplication>[];
    for (final row in rows) {
      final jobJson = row['job'];
      if (jobJson is! Map<String, dynamic>) continue;
      out.add(MyApplication(
        application: Application.fromJson(row),
        job: Job.fromJson(jobJson),
      ));
    }
    return out;
  }

  Future<Job> postJob({
    required String trade,
    required String? title,
    required String? description,
    required String gov,
    required String areaName,
    required DateTime workDate,
    required int pay,
    required int workers,
    required String phone,
    double? jobLat,
    double? jobLng,
  }) async {
    final dateStr =
        '${workDate.year.toString().padLeft(4, '0')}-${workDate.month.toString().padLeft(2, '0')}-${workDate.day.toString().padLeft(2, '0')}';
    final row = await api.insert('jobs', {
      'employer_id': me!.id,
      'trade': trade,
      'title': (title != null && title.trim().isNotEmpty) ? title.trim() : null,
      'description': (description != null && description.trim().isNotEmpty)
          ? description.trim()
          : null,
      'governorate': gov,
      'area': areaName.trim(),
      'lat': jobLat ?? lat ?? governorateByName(gov).lat,
      'lng': jobLng ?? lng ?? governorateByName(gov).lng,
      'work_date': dateStr,
      'pay_amount': pay,
      'workers_needed': workers,
      'contact_phone': phone.trim(),
    });
    final job = Job.fromJson(row);
    myJobs.insert(0, job);
    jobs.insert(0, job);
    _applyDistances();
    notifyListeners();
    return job;
  }

  Future<void> completeJob(String jobId) async {
    await api.rpc('complete_job', {'p_job': jobId});
    await loadMyJobs();
    await refreshMe();
    notifyListeners();
  }

  Future<void> deleteJob(String jobId) async {
    await api.update('jobs', {'id': 'eq.$jobId'}, {'status': 'hidden'});
    myJobs.removeWhere((j) => j.id == jobId);
    jobs.removeWhere((j) => j.id == jobId);
    notifyListeners();
  }

  // ---------------------------------------------------------- applications

  Future<List<Application>> applicants(String jobId) async {
    final rows = await api.select('applications', {
      'select':
          '*,worker:profiles!applications_worker_id_fkey(id,full_name,phone,rating_sum,rating_count,jobs_done,area,governorate)',
      'job_id': 'eq.$jobId',
      'order': 'created_at.asc',
    });
    return rows.map(Application.fromJson).toList();
  }

  Future<String> applyToJob(Job job) async {
    try {
      await api.insert('applications', {
        'job_id': job.id,
        'worker_id': me!.id,
      });
      return 'تم، صاحب الشغلانة هيشوف إنك جاهز';
    } on ApiException catch (e) {
      if (e.status == 409) return 'انت قايم على الشغلانة دي بالفعل';
      rethrow;
    }
  }

  Future<void> setApplicationStatus(String id, String status) async {
    await api.update('applications', {'id': 'eq.$id'}, {'status': status});
  }

  // --------------------------------------------------------------- ratings

  Future<void> rate({
    required String jobId,
    required String rateeId,
    required int stars,
    String? comment,
  }) async {
    await api.insert('ratings', {
      'job_id': jobId,
      'rater_id': me!.id,
      'ratee_id': rateeId,
      'stars': stars,
      'comment': (comment != null && comment.trim().isNotEmpty)
          ? comment.trim()
          : null,
    });
    await refreshMe();
  }

  Future<List<Rating>> ratingsFor(String profileId) async {
    final rows = await api.select('ratings', {
      'select': '*,rater:profiles!ratings_rater_id_fkey(full_name)',
      'ratee_id': 'eq.$profileId',
      'order': 'created_at.desc',
      'limit': '30',
    });
    return rows.map(Rating.fromJson).toList();
  }

  Future<void> reportJob(String jobId, String reason) async {
    await api.insert('reports', {
      'job_id': jobId,
      'reporter_id': me!.id,
      'reason': reason,
    });
    hiddenJobIds.add(jobId);
    notifyListeners();
  }
}
