# GraderHub

**Grader hiring without the spreadsheet.** GraderHub is a Ruby on Rails app for running the grader cycle in Ohio State's Computer Science and Engineering department, where roughly 60 student graders are matched to course sections every term. Students apply once with ranked course picks, instructors vouch for the people they trust, and admins see exactly which sections still need help.

![GraderHub landing page](docs/screenshots/landing.png)

<details>
<summary>Dark theme</summary>

![GraderHub landing page in the dark theme](docs/screenshots/landing-dark.png)
</details>

---

## Highlights

- **Live staffing dashboard.** KPIs for open grader spots, sections needing help and the review queue. Each section has a progress bar and an inline stepper; changes save in the background and the totals update instantly.
- **One click decisions with undo.** Approve or reject an application in place. The row, the status tab counts and a toast with an **Undo** button all update through Turbo Streams, without a page reload.
- **Drag to rank.** Students rank up to five courses by dragging rows or using the arrow buttons. Ranks renumber live, moves are announced to screen readers, and the server normalises ranks so gaps never get saved.
- **Instant catalog search.** Results refresh as you type inside a Turbo Frame, matches are highlighted, filters live in the URL, and `/` jumps to the search box.
- **Command palette.** Press `Ctrl K` (or `⌘K`) to jump to any page, action or course from anywhere.
- **Light and dark themes** that follow the OS by default and remember your choice, with no flash on load.
- **Role aware everywhere.** Students, instructors and admins each get their own navigation, calls to action and permissions, all covered by tests.

| Admin dashboard | Reviewing applications |
|---|---|
| ![Admin dashboard with staffing steppers](docs/screenshots/dashboard.png) | ![Applications list with status tabs and an undo toast](docs/screenshots/review.png) |

| Ranked course choices | Command palette |
|---|---|
| ![Reorderable course preference list](docs/screenshots/rank.png) | ![Command palette filtering courses](docs/screenshots/palette.png) |

| Live catalog search | On a phone |
|---|---|
| ![Course catalog filtered by a search term](docs/screenshots/catalog.png) | ![Dashboard on a phone in the dark theme](docs/screenshots/mobile.png) |

---

## Quick start

Requirements: Ruby 3.2.9, Bundler and SQLite 3. No Node build step is needed; JavaScript is served with import maps.

```bash
cd graderhub
bundle install
bin/rails db:setup      # creates the database and loads demo data
bin/rails server
```

Open http://localhost:3000.

### Demo accounts

| Role | Email | Password |
|---|---|---|
| Admin | `admin.1@osu.edu` | `AdminPassword123!` |
| Instructor | `instructor.1@osu.edu`, `instructor.2@osu.edu` | `Password123!` |
| Student | `student.1@osu.edu` to `student.5@osu.edu` | `Password123!` |

To start over with fresh demo data at any time:

```bash
bin/rails db:reset
```

---

## How it works

| Role | What they do |
|---|---|
| **Student** | Signs up with an OSU email (approved immediately), applies once per term with availability, experience and up to five ranked courses, and tracks the decision. |
| **Instructor** | Requests access (an admin approves it), endorses students or requests a grader for a specific section, and reviews applicants. |
| **Admin** | Approves staff accounts, tracks grader needs per section, decides on applications and keeps the course catalog in sync with the OSU class search API. |

### Keyboard shortcuts

| Keys | Where | Action |
|---|---|---|
| `Ctrl K` / `⌘K` | Anywhere | Open the command palette |
| `↑` `↓` `Enter` | Command palette | Move and open |
| `/` | Course catalog | Focus search |
| `Esc` | Catalog search | Clear the search |
| Arrow buttons | Course preferences | Reorder choices without a mouse |

---

## Tech stack

- **Framework:** Ruby on Rails 7.2 on Ruby 3.2.9
- **Database:** SQLite in development and test
- **Auth:** Devise with role based approval (student, instructor, admin)
- **Frontend:** Hotwire (Turbo Drive, Frames and Streams) with Stimulus controllers, served through import maps
- **UI:** Bootstrap 5.3 mapped onto a small token based design system, Bootstrap Icons, Geist and Geist Mono
- **Integrations:** HTTParty client for the OSU class search API
- **Pagination:** Kaminari
- **Tests:** Minitest (models, controllers, helpers and the API service)

### Frontend architecture

All styling lives in `app/assets/stylesheets/application.css`. Semantic tokens (`--gh-*`) define colors, radii, shadows and motion for both themes, and Bootstrap's own `--bs-*` variables are mapped onto them, so stock Bootstrap components follow the active theme automatically. Motion respects `prefers-reduced-motion`.

Interactive behavior is split into small Stimulus controllers in `app/javascript/controllers`:

| Controller | Purpose |
|---|---|
| `autosubmit` | Debounced live filtering for the catalog, plus the `/` and `Esc` shortcuts |
| `rank_list` | Drag and keyboard reordering of ranked course choices |
| `stepper` | Inline graders required control with background saves and rollback on error |
| `staffing` | Keeps dashboard KPIs in sync and filters the staffing list |
| `palette` | Command palette search, keyboard navigation and Turbo visits |
| `toast` | Auto dismissing notifications that pause on hover or focus |
| `theme` | Light and dark theme toggle |
| `list_filter` | Instant filtering for the user list |
| `counter`, `password_visibility`, `role_hint` | Landing stats, password reveal, signup role guidance |

Application decisions (`approve`, `reject`, `reopen`) respond with `applications/decision.turbo_stream.erb`, which replaces or removes the row, refreshes the status tabs and appends an undo toast.

---

## OSU integrations

### Class search API

Admins reload the catalog from `Admin > Reload course catalog` or the catalog page, choosing a campus and term. The service in `app/services/osu_api_service.rb` fetches every page of results **before** touching the database, then swaps the catalog inside a single transaction, so an outage or an empty response never leaves you without courses.

Term codes are `1` + the two digit year + a season digit:

| Code | Term |
|---|---|
| 1258 | Autumn 2025 |
| 1254 | Summer 2025 |
| 1252 | Spring 2025 |

The season digit is 2 for Spring, 4 for Summer and 8 for Autumn.

### Directory lookup

Staff reviewing an application get a link to OSU's Find People directory, prefilled with the applicant's email, to confirm who they are.

---

## Data model

| Model | Notes |
|---|---|
| `User` | Devise account with a `role` enum and an `approved` flag |
| `Application` | One per student per term, with status `pending`, `approved` or `rejected` |
| `CoursePreference` | Ranked course choice on an application, with interest level and notes |
| `Course` | Catalog entry imported from the OSU API |
| `Semester`, `Section` | Course sections and how many graders each needs |
| `Assignment` | A grader assigned to a section |
| `Recommendation` | Instructor endorsement or a request for a specific section |

---

## Testing

```bash
cd graderhub
bin/rails test
```

The suite covers authorization rules, Turbo Stream responses, the API service (stubbed), the dashboard JSON endpoint and the main pages for each role. Tests run in parallel where the OS supports process forking and serially on Windows.

---

## Project structure

```
graderhub/
├── app/
│   ├── assets/stylesheets/application.css   # design tokens and components
│   ├── controllers/                         # includes admin/ namespace
│   ├── helpers/application_helper.rb        # nav, badges, command palette entries
│   ├── javascript/controllers/              # Stimulus controllers
│   ├── models/
│   ├── services/osu_api_service.rb          # OSU class search client
│   └── views/                               # layouts/, applications/, admin/, auth/ ...
├── config/routes.rb
├── db/                                      # migrations, schema, seeds
└── test/                                    # controllers, models, helpers, services
docs/screenshots/                            # images used in this README
```

---

## Troubleshooting

**`bundle install` fails on sqlite3 (Windows).** Install Ruby with the DevKit, then run `bundle install` again.

**Port 3000 is already in use.** Stop the other server, or run `bin/rails server -p 3001`.

**Pending migrations.** Run `bin/rails db:migrate`, or `bin/rails db:reset` to rebuild with demo data.

**Course reload fails.** The OSU API may be unavailable or the term code may be wrong. The existing catalog is kept, and the error appears as a notification.

**First test run errors on Windows with a Sprockets "Permission denied" rename.** This is a cold asset cache race on Windows. Run the tests again.

---

## License

Released under the [MIT License](LICENSE).
