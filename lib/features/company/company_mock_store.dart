import 'package:flutter/foundation.dart';

import '../../core/models/application.dart';
import '../../core/models/job.dart';
import '../../core/models/project.dart';
import '../../core/models/score_item.dart';

/// In-memory mock store for Company screens until Auth & Firestore streams
/// are connected. Uses the exact data models in `lib/core/models/`.
class CompanyMockStore extends ChangeNotifier {
  CompanyMockStore._();
  static final CompanyMockStore instance = CompanyMockStore._();

  static const String currentCompanyId = 'company_techpulse';
  static const String currentCompanyName = 'TechPulse Labs';

  final List<Job> _jobs = [
    Job(
      id: 'job_frontend_sr',
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: 'Senior Frontend Engineer',
      description:
          'Lead frontend architecture for our real-time collaborative workspace. Build accessible, high-responsiveness interfaces with predictable state management and strong automated test coverage.',
      skills: ['React', 'TypeScript', 'Tailwind CSS', 'Next.js'],
      level: 'Senior',
      status: JobStatus.open,
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ),
    Job(
      id: 'job_backend_sr',
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: 'Backend Node.js Developer',
      description:
          'Design low-latency REST APIs, background job queues, and resilient relational schemas for high-throughput hiring workflows.',
      skills: ['Node.js', 'PostgreSQL', 'Redis'],
      level: 'Senior',
      status: JobStatus.open,
      createdAt: DateTime.now().subtract(const Duration(days: 5)),
    ),
    Job(
      id: 'job_ai_intern',
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: 'Applied AI Engineer',
      description:
          'Build structured LLM evaluation pipelines, prompt validation harnesses, and repository static analysis tools.',
      skills: ['Python', 'FastAPI', 'Docker'],
      level: 'Junior',
      status: JobStatus.closed,
      createdAt: DateTime.now().subtract(const Duration(days: 12)),
    ),
  ];

  final Map<String, Project> _projectsByJobId = {
    'job_frontend_sr': const Project(
      id: 'job_frontend_sr',
      companyId: currentCompanyId,
      brief:
          'Build a multi-column collaborative Kanban board supporting optimistic drag-and-drop transitions, keyboard accessibility, local persistence fallback, and unit tests for board state reducers.',
      folderStructure: '''kanban-starter/
├── src/components/   # Board, Column, TaskCard
├── src/hooks/        # useOptimisticBoard.ts
├── tests/            # Vitest unit specs
└── README.md         # Setup & architecture notes''',
      starterRepoUrl: 'https://github.com/techpulse-labs/kanban-starter',
    ),
    'job_backend_sr': const Project(
      id: 'job_backend_sr',
      companyId: currentCompanyId,
      brief:
          'Implement an idempotent webhook ingestion service with PostgreSQL transactional outbox storage, Redis rate limiting, and structured error handling.',
      folderStructure: '''webhook-engine-starter/
├── src/routes/       # POST /webhooks, GET /events
├── src/workers/      # Retry queue processor
├── tests/            # Integration tests
└── README.md         # Architecture & trade-offs''',
      starterRepoUrl: 'https://github.com/techpulse-labs/webhook-starter',
    ),
    'job_ai_intern': const Project(
      id: 'job_ai_intern',
      companyId: currentCompanyId,
      brief:
          'Build a repository analyzer CLI that parses a project directory tree and produces a structured JSON quality report with deterministic schema validation.',
      folderStructure: '''repo-analyzer-starter/
├── app/parser.py     # AST & directory walker
├── app/schemas.py    # Pydantic output models
├── tests/            # Pytest suite
└── README.md         # Usage instructions''',
      starterRepoUrl: 'https://github.com/techpulse-labs/repo-analyzer',
    ),
  };

  final List<Application> _applications = [
    Application(
      id: 'job_frontend_sr_cand_meera',
      jobId: 'job_frontend_sr',
      candidateId: 'cand_meera',
      companyId: currentCompanyId,
      jobTitle: 'Senior Frontend Engineer',
      candidateName: 'Meera Krishnan',
      status: ApplicationStatus.graded,
      appliedAt: DateTime.now().subtract(const Duration(hours: 30)),
      dueAt: DateTime.now().add(const Duration(hours: 42)),
      submittedAt: DateTime.now().subtract(const Duration(hours: 3)),
      repoUrl: 'https://github.com/meerak-dev/pulse-kanban-board',
      resumeUrl: 'https://meerak.dev/resume.pdf',
      aiUsageNote:
          'Used Claude to scaffold Vitest unit test mocks and verify ARIA keyboard attributes; wrote the optimistic drag-and-drop state reducer and local storage sync manually.',
      score: 94,
      feedback:
          'Strong modular React architecture with clean TypeScript interfaces, deterministic reducer transitions, and thorough test coverage across edge cases.',
      breakdown: const [
        ScoreItem(
          criterion: 'Architecture & State Design',
          points: 29,
          maxPoints: 30,
          reason:
              'Clean separation between UI components and state reducer with predictable optimistic rollback.',
        ),
        ScoreItem(
          criterion: 'Code Quality & Type Safety',
          points: 24,
          maxPoints: 25,
          reason:
              'Strict TypeScript types throughout with zero any-casts and clear error boundaries.',
        ),
        ScoreItem(
          criterion: 'UI Polish & Accessibility',
          points: 23,
          maxPoints: 25,
          reason:
              'Responsive layout with full keyboard focus navigation and clear empty/loading states.',
        ),
        ScoreItem(
          criterion: 'Tests & AI Usage Transparency',
          points: 18,
          maxPoints: 20,
          reason:
              '14 unit tests passing and clear disclosure of where AI assistance was applied.',
        ),
      ],
    ),
    Application(
      id: 'job_frontend_sr_cand_rohan',
      jobId: 'job_frontend_sr',
      candidateId: 'cand_rohan',
      companyId: currentCompanyId,
      jobTitle: 'Senior Frontend Engineer',
      candidateName: 'Rohan Deshmukh',
      status: ApplicationStatus.graded,
      appliedAt: DateTime.now().subtract(const Duration(hours: 40)),
      dueAt: DateTime.now().add(const Duration(hours: 32)),
      submittedAt: DateTime.now().subtract(const Duration(hours: 6)),
      repoUrl: 'https://github.com/rohandeshmukh/kanban-flow',
      resumeUrl: 'https://rohandeshmukh.in/resume.pdf',
      aiUsageNote:
          'Used GitHub Copilot for Tailwind utility suggestions and README formatting.',
      score: 86,
      feedback:
          'Well-structured component hierarchy and smooth card reordering. Adding tests for corrupted localStorage payloads would strengthen resilience.',
      breakdown: const [
        ScoreItem(
          criterion: 'Architecture & State Design',
          points: 26,
          maxPoints: 30,
          reason:
              'Solid custom hook structure; column move logic could be extracted from the view layer.',
        ),
        ScoreItem(
          criterion: 'Code Quality & Type Safety',
          points: 22,
          maxPoints: 25,
          reason:
              'Readable TypeScript code with consistent naming conventions.',
        ),
        ScoreItem(
          criterion: 'UI Polish & Accessibility',
          points: 22,
          maxPoints: 25,
          reason:
              'Clean visual hierarchy; minor horizontal scroll on narrow mobile viewports.',
        ),
        ScoreItem(
          criterion: 'Tests & AI Usage Transparency',
          points: 16,
          maxPoints: 20,
          reason:
              'Core happy-path tests included alongside an honest AI usage note.',
        ),
      ],
    ),
    Application(
      id: 'job_frontend_sr_cand_ananya',
      jobId: 'job_frontend_sr',
      candidateId: 'cand_ananya',
      companyId: currentCompanyId,
      jobTitle: 'Senior Frontend Engineer',
      candidateName: 'Ananya Verma',
      status: ApplicationStatus.submitted,
      appliedAt: DateTime.now().subtract(const Duration(hours: 20)),
      dueAt: DateTime.now().add(const Duration(hours: 52)),
      submittedAt: DateTime.now().subtract(const Duration(minutes: 14)),
      repoUrl: 'https://github.com/ananyaverma/collaborative-board',
      aiUsageNote:
          'Used ChatGPT to brainstorm edge cases for concurrent card edits.',
    ),
    Application(
      id: 'job_frontend_sr_cand_karthik',
      jobId: 'job_frontend_sr',
      candidateId: 'cand_karthik',
      companyId: currentCompanyId,
      jobTitle: 'Senior Frontend Engineer',
      candidateName: 'Karthik Nair',
      status: ApplicationStatus.applied,
      appliedAt: DateTime.now().subtract(const Duration(hours: 18)),
      dueAt: DateTime.now().add(const Duration(hours: 54)),
    ),
    Application(
      id: 'job_backend_sr_cand_vikram',
      jobId: 'job_backend_sr',
      candidateId: 'cand_vikram',
      companyId: currentCompanyId,
      jobTitle: 'Backend Node.js Developer',
      candidateName: 'Vikram Sethi',
      status: ApplicationStatus.graded,
      appliedAt: DateTime.now().subtract(const Duration(hours: 50)),
      dueAt: DateTime.now().add(const Duration(hours: 22)),
      submittedAt: DateTime.now().subtract(const Duration(hours: 8)),
      repoUrl: 'https://github.com/vikramsethi/outbox-webhook-service',
      aiUsageNote:
          'Used Cursor to generate Docker Compose setup for Postgres and Redis.',
      score: 91,
      feedback:
          'Production-grade idempotency key handling and clean retry backoff worker implementation.',
      breakdown: const [
        ScoreItem(
          criterion: 'API & Idempotency Design',
          points: 33,
          maxPoints: 35,
          reason:
              'Transactional outbox prevents duplicate event processing under concurrent retries.',
        ),
        ScoreItem(
          criterion: 'Database & Queue Reliability',
          points: 31,
          maxPoints: 35,
          reason:
              'Proper indexing on idempotency keys and exponential backoff logic.',
        ),
        ScoreItem(
          criterion: 'Testing & Documentation',
          points: 27,
          maxPoints: 30,
          reason:
              'Clear setup instructions and integration tests covering retry failures.',
        ),
      ],
    ),
  ];

  List<Job> get jobs => List.unmodifiable(_jobs);
  List<Application> get applications => List.unmodifiable(_applications);

  Job? getJobById(String? jobId) {
    if (jobId == null) return _jobs.isNotEmpty ? _jobs.first : null;
    try {
      return _jobs.firstWhere((j) => j.id == jobId);
    } catch (_) {
      return null;
    }
  }

  Project? getProjectForJob(String jobId) => _projectsByJobId[jobId];

  List<Application> applicationsForJob(String jobId) {
    final list = _applications.where((a) => a.jobId == jobId).toList();
    list.sort((a, b) {
      final aScore = a.score ?? -1;
      final bScore = b.score ?? -1;
      return bScore.compareTo(aScore);
    });
    return list;
  }

  Application? getApplicationById(String? appId) {
    if (appId == null) {
      return _applications.isNotEmpty ? _applications.first : null;
    }
    try {
      return _applications.firstWhere((a) => a.id == appId);
    } catch (_) {
      return null;
    }
  }

  /// Generates a realistic take-home project preview from form inputs.
  static Project generateProjectPreview({
    required String title,
    required String level,
    required List<String> skills,
  }) {
    final cleanTitle =
        title.trim().isEmpty ? 'Software Engineer' : title.trim();
    final primarySkills =
        skills.isEmpty ? 'TypeScript & REST APIs' : skills.take(3).join(', ');
    final scopeNote = level == 'Junior'
        ? 'Focus on clean fundamentals, clear README setup, and core happy-path unit tests.'
        : level == 'Senior'
            ? 'Include architectural trade-offs, resilient error handling, and automated test coverage.'
            : 'Demonstrate clean modular design, edge-case validation, and unit tests.';

    return Project(
      id: 'preview',
      companyId: currentCompanyId,
      brief:
          'Build a production-grade solution for the $cleanTitle role using $primarySkills. $scopeNote',
      folderStructure: '''project-starter/
├── src/
│   ├── core/          # Domain logic & validation
│   └── handlers/      # UI or API entry points
├── tests/             # Automated unit & integration tests
└── README.md          # Setup guide & design decisions''',
      starterRepoUrl: 'https://github.com/techpulse-labs/starter-template',
    );
  }

  Job createRole({
    required String title,
    required String description,
    required String level,
    required List<String> skills,
    Project? generatedProject,
  }) {
    final id = 'job_${DateTime.now().millisecondsSinceEpoch}';
    final job = Job(
      id: id,
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: title.trim(),
      description: description.trim(),
      skills: skills,
      level: level,
      status: JobStatus.open,
      createdAt: DateTime.now(),
    );
    _jobs.insert(0, job);

    final preview = generatedProject ??
        generateProjectPreview(title: title, level: level, skills: skills);
    _projectsByJobId[id] = Project(
      id: id,
      companyId: currentCompanyId,
      brief: preview.brief,
      folderStructure: preview.folderStructure,
      starterRepoUrl: preview.starterRepoUrl,
    );

    notifyListeners();
    return job;
  }

  void closeRole(String jobId) {
    final idx = _jobs.indexWhere((j) => j.id == jobId);
    if (idx == -1) return;
    final old = _jobs[idx];
    _jobs[idx] = Job(
      id: old.id,
      companyId: old.companyId,
      companyName: old.companyName,
      title: old.title,
      description: old.description,
      skills: old.skills,
      level: old.level,
      status: JobStatus.closed,
      createdAt: old.createdAt,
    );
    notifyListeners();
  }
}