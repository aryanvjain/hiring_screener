import 'package:flutter/foundation.dart';

import '../../core/models/application.dart';
import '../../core/models/job.dart';
import '../../core/models/project.dart';
import '../../core/models/score_item.dart';

class CompanyMockStore extends ChangeNotifier {
  CompanyMockStore._() {
    _seedData();
  }

  static final CompanyMockStore instance = CompanyMockStore._();

  static const String currentCompanyId = 'company_techpulse_01';
  static const String currentCompanyName = 'TechPulse Labs';

  final List<Job> _jobs = [];
  final Map<String, Project> _projectsByJobId = {};
  final List<Application> _applications = [];

  List<Job> get jobs => List.unmodifiable(_jobs);
  List<Application> get applications => List.unmodifiable(_applications);

  Job? getJobById(String? jobId) {
    if (_jobs.isEmpty) return null;
    if (jobId == null) return _jobs.first;
    try {
      return _jobs.firstWhere((j) => j.id == jobId);
    } catch (_) {
      return _jobs.first;
    }
  }

  Project? getProjectForJob(String jobId) => _projectsByJobId[jobId];

  List<Application> applicationsForJob(String jobId) {
    final list = _applications.where((a) => a.jobId == jobId).toList();
    list.sort((a, b) {
      final scoreA = a.score ?? -1;
      final scoreB = b.score ?? -1;
      if (scoreA != scoreB) return scoreB.compareTo(scoreA);
      return a.status.index.compareTo(b.status.index);
    });
    return list;
  }

  Application? getApplicationById(String? applicationId) {
    if (_applications.isEmpty) return null;
    if (applicationId == null) {
      return _applications.firstWhere(
        (a) => a.status == ApplicationStatus.graded,
        orElse: () => _applications.first,
      );
    }
    try {
      return _applications.firstWhere((a) => a.id == applicationId);
    } catch (_) {
      return _applications.first;
    }
  }

  Job createRole({
    required String title,
    required String description,
    required String level,
    required List<String> skills,
    required Project generatedProject,
  }) {
    final newId = 'job_${DateTime.now().millisecondsSinceEpoch}';
    final job = Job(
      id: newId,
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: title.trim(),
      description: description.trim(),
      level: level,
      skills: skills,
      status: JobStatus.open,
      createdAt: DateTime.now(),
    );

    _jobs.insert(0, job);
    _projectsByJobId[newId] = Project(
      id: newId,
      companyId: currentCompanyId,
      brief: generatedProject.brief,
      folderStructure: generatedProject.folderStructure,
      starterRepoUrl: generatedProject.starterRepoUrl,
    );
    notifyListeners();
    return job;
  }

  void closeRole(String jobId) {
    final index = _jobs.indexWhere((j) => j.id == jobId);
    if (index == -1) return;
    final old = _jobs[index];
    _jobs[index] = Job(
      id: old.id,
      companyId: old.companyId,
      companyName: old.companyName,
      title: old.title,
      description: old.description,
      level: old.level,
      skills: old.skills,
      status: JobStatus.closed,
      createdAt: old.createdAt,
    );
    notifyListeners();
  }

  void deleteRole(String jobId) {
    _jobs.removeWhere((j) => j.id == jobId);
    _projectsByJobId.remove(jobId);
    _applications.removeWhere((a) => a.jobId == jobId);
    notifyListeners();
  }

  static Project generateProjectPreview({
    required String title,
    required String level,
    required List<String> skills,
  }) {
    final cleanTitle =
        title.trim().isEmpty ? 'Full-Stack Application' : title.trim();
    final skillSummary =
        skills.isEmpty ? 'clean architecture and testing' : skills.join(', ');
    final slug = cleanTitle
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');

    return Project(
      id: 'preview',
      companyId: currentCompanyId,
      brief:
          'Build a production-grade solution for the $cleanTitle ($level) role using $skillSummary. '
          'Implement core CRUD workflows, resilient error handling, clear documentation, and unit tests. '
          'Candidates have 3 days from applying to submit their GitHub repository and AI usage note.',
      folderStructure: '''$slug-starter/
├── src/
│   ├── features/        # Core domain modules & state logic
│   ├── services/        # API / data layer & validation
│   └── utils/           # Shared helpers & error handlers
├── tests/               # Unit & integration test suite
└── README.md            # Setup instructions & architectural notes''',
      starterRepoUrl: 'https://github.com/techpulse-labs/$slug-starter',
    );
  }

  void _seedData() {
    final now = DateTime.now();

    const job1 = Job(
      id: 'job_fe_01',
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: 'Senior Frontend Engineer',
      description:
          'Lead frontend architecture for our real-time collaborative workspace. '
          'Build accessible, high-responsiveness interfaces with predictable state management and strong automated test coverage.',
      level: 'Mid-Senior',
      skills: ['React', 'TypeScript', 'Tailwind CSS', 'Next.js'],
      status: JobStatus.open,
    );

    const job2 = Job(
      id: 'job_be_02',
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: 'Backend Node.js Developer',
      description:
          'Design low-latency REST APIs, background job queues, and resilient relational schemas powering automated evaluation pipelines.',
      level: 'Senior',
      skills: ['Node.js', 'PostgreSQL', 'Redis', 'Docker'],
      status: JobStatus.open,
    );

    const job3 = Job(
      id: 'job_ai_03',
      companyId: currentCompanyId,
      companyName: currentCompanyName,
      title: 'Applied AI Engineer',
      description:
          'Build structured LLM evaluation pipelines, prompt validation harnesses, and deterministic JSON output parsers.',
      level: 'Junior',
      skills: ['Python', 'FastAPI', 'Pytest'],
      status: JobStatus.closed,
    );

    _jobs.addAll([
      Job(
        id: job1.id,
        companyId: job1.companyId,
        companyName: job1.companyName,
        title: job1.title,
        description: job1.description,
        level: job1.level,
        skills: job1.skills,
        status: job1.status,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Job(
        id: job2.id,
        companyId: job2.companyId,
        companyName: job2.companyName,
        title: job2.title,
        description: job2.description,
        level: job2.level,
        skills: job2.skills,
        status: job2.status,
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Job(
        id: job3.id,
        companyId: job3.companyId,
        companyName: job3.companyName,
        title: job3.title,
        description: job3.description,
        level: job3.level,
        skills: job3.skills,
        status: job3.status,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
    ]);

    _projectsByJobId[job1.id] = const Project(
      id: 'job_fe_01',
      companyId: currentCompanyId,
      brief:
          'Build a multi-column collaborative task board with optimistic drag-and-drop updates, '
          'keyboard accessibility, offline persistence fallback, and unit tests for state transitions.',
      folderStructure: '''kanban-starter/
├── src/
│   ├── components/      # Board, Column, TaskCard
│   ├── hooks/           # useOptimisticBoard.ts
│   └── types/           # Strict domain models
├── tests/               # Component & reducer tests
└── README.md            # Setup & design decisions''',
      starterRepoUrl: 'https://github.com/techpulse-labs/kanban-starter',
    );

    _projectsByJobId[job2.id] = const Project(
      id: 'job_be_02',
      companyId: currentCompanyId,
      brief:
          'Implement an idempotent webhook ingestion service with PostgreSQL persistence, '
          'Redis rate limiting, structured error responses, and integration tests.',
      folderStructure: '''webhook-service/
├── src/
│   ├── routes/          # Ingestion & health endpoints
│   ├── workers/         # Retry queue processor
│   └── db/              # Migrations & repositories
├── tests/               # API & idempotency tests
└── README.md            # Architecture & local setup''',
      starterRepoUrl: 'https://github.com/techpulse-labs/webhook-starter',
    );

    _projectsByJobId[job3.id] = const Project(
      id: 'job_ai_03',
      companyId: currentCompanyId,
      brief:
          'Create a schema-validated code review summarizer API using FastAPI and Pydantic '
          'with deterministic retry handling and unit tests.',
      folderStructure: '''ai-reviewer/
├── app/
│   ├── schemas.py       # Pydantic output contracts
│   └── evaluator.py     # Prompt & parser pipeline
├── tests/               # Pytest fixtures & mocks
└── README.md''',
    );

    _applications.addAll([
      Application(
        id: 'job_fe_01_cand_01',
        jobId: 'job_fe_01',
        candidateId: 'cand_01',
        companyId: currentCompanyId,
        jobTitle: 'Senior Frontend Engineer',
        candidateName: 'Meera Krishnan',
        status: ApplicationStatus.graded,
        appliedAt: now.subtract(const Duration(days: 2)),
        dueAt: now.add(const Duration(days: 1)),
        submittedAt: now.subtract(const Duration(hours: 4)),
        resumeUrl: 'https://meerakrishnan.dev/resume.pdf',
        repoUrl: 'https://github.com/meerak/pulse-board',
        aiUsageNote:
            'Used Claude to scaffold unit test mocks and check ARIA keyboard attributes; '
            'wrote the optimistic state reducer and drag-and-drop logic manually.',
        score: 94,
        feedback:
            'Clean modular component boundaries with strict TypeScript types across hooks and state transitions. '
            'Error handling and optimistic rollback are thoughtfully implemented, and the AI usage note aligns closely with the commit history.',
        breakdown: const [
          ScoreItem(
            criterion: 'Architecture & State Management',
            points: 29,
            maxPoints: 30,
            reason:
                'Predictable reducer pattern with clean separation between UI components and state mutations.',
          ),
          ScoreItem(
            criterion: 'Code Quality & Type Safety',
            points: 24,
            maxPoints: 25,
            reason:
                'Zero unsafe casts, well-named abstractions, and consistent error boundary coverage.',
          ),
          ScoreItem(
            criterion: 'UI Responsiveness & Accessibility',
            points: 22,
            maxPoints: 25,
            reason:
                'Full keyboard navigation and responsive layout; minor horizontal padding tightness on narrow screens.',
          ),
          ScoreItem(
            criterion: 'Documentation & AI Transparency',
            points: 19,
            maxPoints: 20,
            reason:
                'Clear README trade-off notes and transparent explanation of where AI assistance was applied.',
          ),
        ],
      ),
      Application(
        id: 'job_fe_01_cand_02',
        jobId: 'job_fe_01',
        candidateId: 'cand_02',
        companyId: currentCompanyId,
        jobTitle: 'Senior Frontend Engineer',
        candidateName: 'Rohan Deshmukh',
        status: ApplicationStatus.graded,
        appliedAt: now.subtract(const Duration(days: 2, hours: 6)),
        dueAt: now.add(const Duration(hours: 18)),
        submittedAt: now.subtract(const Duration(hours: 7)),
        resumeUrl: null,
        repoUrl: 'https://github.com/rohandeshmukh/kanban-workspace',
        aiUsageNote:
            'Used GitHub Copilot for boilerplate Tailwind classes and helper utilities; '
            'manually structured the storage adapter and column filtering.',
        score: 86,
        feedback:
            'Solid implementation with smooth column interactions and readable code structure. '
            'Adding edge-case handling for corrupted local storage payloads would strengthen reliability.',
        breakdown: const [
          ScoreItem(
            criterion: 'Architecture & State Management',
            points: 26,
            maxPoints: 30,
            reason:
                'Well-organized hooks, though board filtering logic is duplicated across two components.',
          ),
          ScoreItem(
            criterion: 'Code Quality & Type Safety',
            points: 22,
            maxPoints: 25,
            reason:
                'Clean TypeScript interfaces with minor missing null checks on storage hydration.',
          ),
          ScoreItem(
            criterion: 'UI Responsiveness & Accessibility',
            points: 21,
            maxPoints: 25,
            reason:
                'Polished card transitions; drag handles lack screen-reader labels.',
          ),
          ScoreItem(
            criterion: 'Documentation & AI Transparency',
            points: 17,
            maxPoints: 20,
            reason:
                'Accurate AI usage summary and concise setup steps in README.',
          ),
        ],
      ),
      Application(
        id: 'job_fe_01_cand_03',
        jobId: 'job_fe_01',
        candidateId: 'cand_03',
        companyId: currentCompanyId,
        jobTitle: 'Senior Frontend Engineer',
        candidateName: 'Ananya Verma',
        status: ApplicationStatus.submitted,
        appliedAt: now.subtract(const Duration(days: 1)),
        dueAt: now.add(const Duration(days: 2)),
        submittedAt: now.subtract(const Duration(minutes: 25)),
        resumeUrl: 'https://ananyaverma.io/cv.pdf',
        repoUrl: 'https://github.com/ananyav/collab-board',
        aiUsageNote:
            'Used ChatGPT to brainstorm data normalization shapes and wrote all React components directly.',
      ),
      Application(
        id: 'job_fe_01_cand_04',
        jobId: 'job_fe_01',
        candidateId: 'cand_04',
        companyId: currentCompanyId,
        jobTitle: 'Senior Frontend Engineer',
        candidateName: 'Karthik Nair',
        status: ApplicationStatus.applied,
        appliedAt: now.subtract(const Duration(hours: 14)),
        dueAt: now.add(const Duration(days: 2, hours: 10)),
        resumeUrl: 'https://karthiknair.dev/resume',
      ),
      Application(
        id: 'job_be_02_cand_05',
        jobId: 'job_be_02',
        candidateId: 'cand_05',
        companyId: currentCompanyId,
        jobTitle: 'Backend Node.js Developer',
        candidateName: 'Siddharth Menon',
        status: ApplicationStatus.graded,
        appliedAt: now.subtract(const Duration(days: 3)),
        dueAt: now.subtract(const Duration(hours: 2)),
        submittedAt: now.subtract(const Duration(days: 1)),
        resumeUrl: 'https://siddharth.dev/resume.pdf',
        repoUrl: 'https://github.com/sidmenon/idempotent-webhooks',
        aiUsageNote:
            'Used AI to review SQL index choices and generate docker-compose configuration.',
        score: 91,
        feedback:
            'Strong idempotency key enforcement at the database transaction layer and clean retry backoff logic.',
        breakdown: const [
          ScoreItem(
            criterion: 'API & Idempotency Design',
            points: 33,
            maxPoints: 35,
            reason:
                'Atomic upsert with unique constraint prevents duplicate event processing under concurrency.',
          ),
          ScoreItem(
            criterion: 'Error Handling & Resilience',
            points: 27,
            maxPoints: 30,
            reason:
                'Dead-letter queue handling is clear; rate-limit headers could be more descriptive.',
          ),
          ScoreItem(
            criterion: 'Code Clarity & Documentation',
            points: 31,
            maxPoints: 35,
            reason:
                'Well-structured service modules and clear local setup instructions.',
          ),
        ],
      ),
    ]);
  }
}