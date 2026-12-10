# Read before you build

A 5 minute read. Where this and the design images (`hiring_screens_360x800/`) disagree, this wins.

## The app

Companies post roles. The AI makes one take-home project and a hidden rubric per role. A candidate applies, builds the project in their own GitHub repo, and submits the link plus a note on how they used AI. The AI grades the code and explains every score. The company sees a ranked shortlist.

Work in your own folder (`lib/features/company/` or `lib/features/candidate/`), use feature branches, and open PRs into `main`.

## The data

Everything is in Firestore. Each kind of document has a Dart class in `lib/core/models/`.

| Collection | Class | Doc ID | What it is |
|---|---|---|---|
| `users` | `AppUser` | uid | name, email, `accountType` (company or candidate) |
| `jobs` | `Job` | jobId | a posted role: title, description, level, skills, status (`open` or `closed`) |
| `projects` | `Project` | jobId | the AI project: brief, folder structure |
| `rubrics` | none | jobId | hidden grading rubric (only the Cloud Function touches it) |
| `applications` | `Application` | `jobId_candidateId` | one candidate on one job: status, dueAt, repoUrl, aiUsageNote, score, feedback, breakdown |

`ScoreItem` is one line of the score breakdown (criterion, points, maxPoints, reason), stored inside an application.

An application ID is `jobId_candidateId`, so nobody can apply to the same job twice. `jobTitle`, `candidateName` and `companyName` are copies stored so lists don't need extra reads.

### Using the classes

Don't read `data['title']` in a screen. Convert to a class first, so a typo is a red underline instead of a silent bug.

```dart
// one document
final doc = await FirebaseFirestore.instance.collection('jobs').doc(jobId).get();
final job = Job.fromMap(doc.id, doc.data()!);

// a live list
FirebaseFirestore.instance
    .collection('jobs')
    .where('companyId', isEqualTo: myUid)
    .snapshots()
    .map((s) => s.docs.map((d) => Job.fromMap(d.id, d.data())).toList());

// saving
await collection.doc(id).set(job.toMap());
```

`toMap()` leaves out the id, dates, and anything the AI writes (score, feedback, breakdown), so a screen can't overwrite a grade by accident.

You can build screens now with fake objects (`Job(...)` with made up values) and plug in real data once login is done.

Need a new field? You can add it, but tell the team first, because the Cloud Functions and security rules use the same field names.

## Product rules (these matter)

1. The deadline is **3 days from applying**. Use `dueAt`, never type "48h" or "72h".
2. Candidates **can't see the project until they apply**. No project name or details on Candidate home or Role detail.
3. Candidates **never see the rubric** before grading.
4. Candidates never see other candidates or ranks.
5. Only show data that exists in the models. No salary, location, Remote/Hybrid, years of experience, category chips, bookmarks or tags.
6. Don't claim the AI runs code or measures test coverage. Loading text: "AI is reviewing your code".
7. No "hire / no hire" wording. The AI explains scores, the company decides.
8. The UI says "role", the code says `job`.

## Where the design differs

- Candidate detail gets a resume link (or "No resume provided").
- Candidate home: mark roles the candidate already applied to with an "Applied" tag.
- My Project is a **list of in progress applications**, each with its own countdown.

## Every screen

Handle loading, empty and error (error has a "Try again"). Applications can be in progress, time expired, under review, or graded.

## Colours and the theme

The design colours and text sizes live in `lib/core/theme.dart`, so you don't type hex codes in screens.

**Automatic** (just use normal widgets):
- A plain `ElevatedButton` is indigo, 48 high, with rounded corners.
- Text fields, cards, the app bar and the screen background already match the design.
- Text styles: `Theme.of(context).textTheme.headlineMedium` (H1 24 bold), `titleMedium` (H2 18), `bodyMedium` (14), `bodySmall` (12 caption).

```dart
// No colours or sizes typed anywhere, and this already looks like the design:
Column(
  children: [
    Text('Backend Engineer', style: Theme.of(context).textTheme.titleMedium),
    Text('Posted 2 days ago', style: Theme.of(context).textTheme.bodySmall),
    const TextField(decoration: InputDecoration(hintText: 'GitHub repo URL')),
    ElevatedButton(onPressed: () {}, child: const Text('Apply')),
  ],
)
```

**Manual** (pick the colour from `AppColors` yourself, with `import 'package:hiring_screener/core/theme.dart';`):

| Colour | Use it for |
|---|---|
| `AppColors.indigo` | Primary actions, links, highlights |
| `AppColors.emerald` | Success: Graded, good scores, Applied |
| `AppColors.amber` | Waiting: Under AI review, In progress, time running low |
| `AppColors.red` | Errors, Time expired, Close Role |
| `AppColors.grey` | Secondary text, dates, hints |

Keep statuses the same colour on every screen, so check this table before picking a colour.

## Packages and routes

You have a free hand. Add a package or a route if you need one. Just tell the team in the group so nobody is surprised, and pull `main` before you start so you don't clash.
