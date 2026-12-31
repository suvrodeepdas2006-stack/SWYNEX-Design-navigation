import 'dart:convert';
import 'package:flutter/material.dart';

// Contents of mock-input.json (embedded because DartPad has no asset files).
const String mockInput = '''
[
{"job_id":"JOB-0001","service":"Installation","slot":"14:00","status":"open","technician":"Tech-A"},
{"job_id":"JOB-0002","service":"Installation","slot":"14:00","status":"open","technician":"Tech-B"},
{"job_id":"JOB-0003","service":"Installation","slot":"10:30","status":"pending","technician":"Tech-A"},
{"job_id":"JOB-0004","service":"Repair","slot":"09:00","status":"pending","technician":"Tech-A"},
{"job_id":"JOB-0005","service":"Consultation","slot":"09:00","status":"open","technician":"Tech-A"},
{"job_id":"JOB-0006","service":"Installation","slot":"14:00","status":"closed","technician":"Tech-A"},
{"job_id":"JOB-0007","service":"Installation","slot":"14:00","status":"pending","technician":"Tech-A"},
{"job_id":"JOB-0008","service":"Installation","slot":"14:00","status":"pending","technician":"Tech-B"},
{"job_id":"JOB-0009","service":"Installation","slot":"10:30","status":"closed","technician":"Tech-A"},
{"job_id":"JOB-0010","service":"Installation","slot":"14:00","status":"open","technician":"Tech-A"},
{"job_id":"JOB-0011","service":"Consultation","slot":"14:00","status":"open","technician":"Tech-C"},
{"job_id":"JOB-0012","service":"Installation","slot":"10:30","status":"closed","technician":"Tech-B"},
{"job_id":"JOB-0013","service":"Installation","slot":"14:00","status":"open","technician":"Tech-C"},
{"job_id":"JOB-0014","service":"Consultation","slot":"14:00","status":"pending","technician":"Tech-A"},
{"job_id":"JOB-0015","service":"Repair","slot":"10:30","status":"pending","technician":"Tech-C"},
{"job_id":"JOB-0016","service":"Consultation","slot":"09:00","status":"closed","technician":"Tech-C"},
{"job_id":"JOB-0017","service":"Installation","slot":"09:00","status":"closed","technician":"Tech-C"},
{"job_id":"JOB-0018","service":"Installation","slot":"14:00","status":"open","technician":"Tech-B"},
{"job_id":"JOB-0019","service":"Installation","slot":"10:30","status":"closed","technician":"Tech-A"},
{"job_id":"JOB-0020","service":"Consultation","slot":"14:00","status":"closed","technician":"Tech-C"},
{"job_id":"JOB-0021","service":"Consultation","slot":"10:30","status":"pending","technician":"Tech-A"},
{"job_id":"JOB-0022","service":"Installation","slot":"09:00","status":"pending","technician":"Tech-A"},
{"job_id":"JOB-0023","service":"Consultation","slot":"09:00","status":"pending","technician":"Tech-C"},
{"job_id":"JOB-0024","service":"Installation","slot":"14:00","status":"open","technician":"Tech-B"}
]
''';

// ---------- Model ----------

enum JobStatus { open, pending, closed }

/// Shown for any absent value, so gaps are visible and never guessed.
String show(String? value) => value ?? '⚠ Missing';

class Job {
  const Job({this.jobId, this.service, this.slot, this.status, this.technician});

  final String? jobId;
  final String? service;
  final String? slot;
  final JobStatus? status; // null = missing or unrecognised
  final String? technician;

  /// Reads one JSON record. Blank or non-text values become null.
  factory Job.fromMap(Map<String, dynamic> map) {
    String? read(String key) {
      final Object? v = map[key];
      return v is String && v.trim().isNotEmpty ? v.trim() : null;
    }

    final String? rawStatus = read('status');
    JobStatus? status;
    for (final s in JobStatus.values) {
      if (s.name == rawStatus) status = s;
    }

    return Job(
      jobId: read('job_id'),
      service: read('service'),
      slot: read('slot'),
      status: status,
      technician: read('technician'),
    );
  }

  bool get canComplete =>
      jobId != null &&
      (status == JobStatus.open || status == JobStatus.pending);

  /// Returns a closed copy; the original object is not changed.
  Job completed() => Job(
        jobId: jobId,
        service: service,
        slot: slot,
        status: JobStatus.closed,
        technician: technician,
      );
}

List<Job> loadJobs() {
  final List<dynamic> data = jsonDecode(mockInput) as List<dynamic>;
  return data
      .map((item) =>
          item is Map<String, dynamic> ? Job.fromMap(item) : const Job())
      .toList();
}

// ---------- Root state ----------

void main() => runApp(const FieldServiceApp());

/// Makes the job list readable from every screen. Screens that call
/// JobStore.of(context) rebuild when the list changes.
class JobStore extends InheritedWidget {
  const JobStore({
    super.key,
    required this.jobs,
    required this.updateJob,
    required this.setJobs,
    required super.child,
  });

  final List<Job> jobs;
  final void Function(Job) updateJob;
  final void Function(List<Job>) setJobs;

  static JobStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<JobStore>()!;

  Job? find(String id) {
    for (final job in jobs) {
      if (job.jobId == id) return job;
    }
    return null;
  }

  @override
  bool updateShouldNotify(JobStore oldWidget) => !identical(jobs, oldWidget.jobs);
}

class FieldServiceApp extends StatefulWidget {
  const FieldServiceApp({super.key});

  @override
  State<FieldServiceApp> createState() => _FieldServiceAppState();
}

class _FieldServiceAppState extends State<FieldServiceApp> {
  List<Job> _jobs = loadJobs();

  void _setJobs(List<Job> jobs) => setState(() => _jobs = jobs);

  void _updateJob(Job updated) {
    // Build a new list so dependent screens know something changed.
    _setJobs([
      for (final job in _jobs) job.jobId == updated.jobId ? updated : job,
    ]);
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final Object? args = settings.arguments;
    final String? id = args is String ? args : null; // no unsafe cast

    final Widget page = switch (settings.name) {
      '/' || '/jobs' => const JobListScreen(),
      '/job-detail' => JobDetailScreen(jobId: id),
      '/job-complete' => JobCompleteScreen(jobId: id),
      _ => const ErrorScreen('Unknown route.'),
    };
    return MaterialPageRoute<dynamic>(
        builder: (_) => page, settings: settings);
  }

  @override
  Widget build(BuildContext context) {
    return JobStore(
      jobs: _jobs,
      updateJob: _updateJob,
      setJobs: _setJobs,
      child: MaterialApp(
        title: 'Field Service Jobs',
        theme: ThemeData(colorSchemeSeed: const Color(0xFF00696D)),
        initialRoute: '/jobs',
        // Start with exactly one page: the job list.
        onGenerateInitialRoutes: (_) => [
          _onGenerateRoute(const RouteSettings(name: '/jobs')),
        ],
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }
}

// ---------- Shared widgets ----------

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

class ErrorScreen extends StatelessWidget {
  const ErrorScreen(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cannot show job')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () => Navigator.of(context)
                  .pushNamedAndRemoveUntil('/jobs', (route) => false),
              child: const Text('Back to job list'),
            ),
          ],
        ),
      ),
    );
  }
}

/// All five fields of a job, one Row each.
class JobFields extends StatelessWidget {
  const JobFields(this.job, {super.key});

  final Job job;

  @override
  Widget build(BuildContext context) {
    final fields = <String, String?>{
      'Job ID': job.jobId,
      'Service': job.service,
      'Slot': job.slot,
      'Status': job.status?.name,
      'Technician': job.technician,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (final field in fields.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    SizedBox(width: 100, child: Text(field.key)),
                    Expanded(
                      child: Text(show(field.value),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------- Screen 1: list ----------

class JobListScreen extends StatelessWidget {
  const JobListScreen({super.key});

  void _runTest(BuildContext context, String test) {
    final store = JobStore.of(context);
    switch (test) {
      case 'empty':
        store.setJobs([]);
      case 'missing':
        // Test fixture only: not part of the dataset.
        store.setJobs([
          const Job(
              jobId: 'TEST-MISSING',
              service: 'Installation',
              status: JobStatus.open),
          ...store.jobs.where((j) => j.jobId != 'TEST-MISSING'),
        ]);
      case 'noArgs':
        Navigator.pushNamed(context, '/job-detail');
      case 'badArgs':
        Navigator.pushNamed(context, '/job-complete', arguments: 123);
      case 'unknown':
        Navigator.pushNamed(context, '/job-detail', arguments: 'JOB-9999');
      case 'reset':
        store.setJobs(loadJobs());
    }
  }

  @override
  Widget build(BuildContext context) {
    final jobs = JobStore.of(context).jobs;
    return Scaffold(
      appBar: AppBar(
        title: Text('Jobs (${jobs.length})'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Test tools',
            icon: const Icon(Icons.science_outlined),
            onSelected: (value) => _runTest(context, value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'empty', child: Text('Empty list')),
              PopupMenuItem(value: 'missing', child: Text('Add missing-field job')),
              PopupMenuItem(value: 'noArgs', child: Text('Open with no arguments')),
              PopupMenuItem(value: 'badArgs', child: Text('Open with bad argument')),
              PopupMenuItem(value: 'unknown', child: Text('Open unknown ID')),
              PopupMenuItem(value: 'reset', child: Text('Reset data')),
            ],
          ),
        ],
      ),
      body: jobs.isEmpty
          ? const Center(
              child: Text('No jobs available. Use Test tools > Reset data.'))
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                final job = jobs[index];
                return Card(
                  child: ListTile(
                    title: Text('${show(job.jobId)}: ${show(job.service)}'),
                    subtitle: Text('Slot: ${show(job.slot)}\n'
                        'Technician: ${show(job.technician)}'),
                    trailing: Text(show(job.status?.name)),
                    onTap: () {
                      if (job.jobId == null) {
                        showMessage(context, 'This record has no job ID.');
                        return;
                      }
                      Navigator.pushNamed(context, '/job-detail',
                          arguments: job.jobId);
                    },
                  ),
                );
              },
            ),
    );
  }
}

// ---------- Screen 2: detail ----------

class JobDetailScreen extends StatelessWidget {
  const JobDetailScreen({super.key, required this.jobId});

  final String? jobId;

  Future<void> _openCompletion(BuildContext context, String id) async {
    // Left untyped on purpose; the type is checked below.
    final Object? result =
        await Navigator.pushNamed(context, '/job-complete', arguments: id);
    if (!context.mounted || result is! Job) return; // back without completing

    JobStore.of(context).updateJob(result);
    showMessage(context, '${result.jobId} marked as closed.');
  }

  @override
  Widget build(BuildContext context) {
    final id = jobId;
    if (id == null) return const ErrorScreen('Missing or invalid job ID.');
    final job = JobStore.of(context).find(id);
    if (job == null) return ErrorScreen('No job found with ID "$id".');

    return Scaffold(
      appBar: AppBar(title: const Text('Job detail')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          JobFields(job),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => _openCompletion(context, id),
            child: const Text('Open job completion'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to job list'),
          ),
        ],
      ),
    );
  }
}

// ---------- Screen 3: completion ----------

class JobCompleteScreen extends StatelessWidget {
  const JobCompleteScreen({super.key, required this.jobId});

  final String? jobId;

  void _complete(BuildContext context, Job job) {
    if (!job.canComplete) {
      showMessage(
        context,
        job.status == JobStatus.closed
            ? 'Rejected: ${job.jobId} is already closed.'
            : 'Rejected: job status is missing or invalid.',
      );
      return; // nothing is changed
    }
    Navigator.pop(context, job.completed());
  }

  @override
  Widget build(BuildContext context) {
    final id = jobId;
    if (id == null) return const ErrorScreen('Missing or invalid job ID.');
    final job = JobStore.of(context).find(id);
    if (job == null) return ErrorScreen('No job found with ID "$id".');

    return Scaffold(
      appBar: AppBar(title: const Text('Job completion')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          JobFields(job),
          const SizedBox(height: 16),
          Text(job.canComplete
              ? 'This job can be completed.'
              : 'This job is not eligible for completion.'),
          const SizedBox(height: 8),
          // Stays enabled so a rejected attempt gives clear feedback.
          ElevatedButton(
            onPressed: () => _complete(context, job),
            child: const Text('Mark as completed'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
