# CONTEXT.md — IT & Networking Internship Study App (Android)

> **Instructions for AI Coding Agents (Cursor, Google Antigravity, etc.):**
> Read this entire specification before generating or modifying any code. Treat this file as the single source of truth for architecture, tech stack, UI rules, data schemas, and build order. Do not add unrequested libraries, backend services, or visual effects.

---

## 1. Project Overview

An **offline-first Android study and quick-reference mobile app** designed to help a Computer Science student prepare for a **Computer Networking or IT Helpdesk/Support Internship**.

- **Core Purpose:** Turn foundational IT and networking study notes into structured, mobile-friendly lessons, step-by-step troubleshooting walkthroughs, active-recall quizzes, and a searchable command-line cheat sheet.
- **Target Platform:** Android (tested via Expo Go on a physical Android device; packaged as an installable `.apk` via EAS Build).
- **Offline Requirement:** 100% functional without internet access. All lesson content is bundled locally as typed JSON/TypeScript modules, and all user progress is stored locally in SQLite.
- **No Backend / No Auth:** Do not add login screens, cloud sync, analytics SDKs, or external API calls in the MVP.

---

## 2. Tech Stack & Dependencies

Use only the following approved stack unless explicitly asked to add something:

| Layer | Technology | Notes |
| --- | --- | --- |
| Framework | **React Native + Expo** (latest stable SDK) | Managed workflow; avoid ejecting |
| Language | **TypeScript** (`strict: true`) | No `any` types; strict interfaces for all data |
| Navigation | **Expo Router** (file-based routing) | Bottom tab navigator + stack detail screens |
| Local Database | **expo-sqlite** | Persist lesson completion, quiz scores, bookmarks |
| Styling | **React Native `StyleSheet`** + centralized `theme.ts` | Keep styling predictable and zero-overhead (or NativeWind only if explicitly requested) |
| Icons | **lucide-react-native** | Crisp, functional line icons (`strokeWidth={1.75}`) |
| Safe Areas | **react-native-safe-area-context** | Proper Android status bar and navigation bar insets |
| Build Tooling | **EAS Build** (`eas.json`) | Cloud APK preview builds without local Android SDK bloat |

### Forbidden Dependencies
- Do **not** install Redux, MobX, Firebase, Supabase, Axios, Lottie, or heavy animation/blur libraries (`expo-blur`, `react-native-linear-gradient`) for the MVP.

---

## 3. UI & Design System Rules

The UI must feel like a **sharp, technical field manual**, not a generic consumer template.

### Visual Principles
- **Flat, High-Contrast Card Layout:** Crisp 1px borders, solid surface colors, clear typographic hierarchy, and generous spacing.
- **Strictly Forbidden:** Glassmorphism, translucent blur cards, neon glow shadows, decorative gradients, stock illustrations, and generic AI dashboard clichés.
- **Dark-First Palette (with Light Mode Token Support):** Default to a high-contrast dark theme that is comfortable for reading technical text on OLED Android displays, with a clean light theme toggle in Settings.
- **Touch Targets:** Minimum `44dp x 44dp` for all interactive buttons, tabs, and list rows.
- **Monospace Code & CLI Blocks:** Render all terminal commands, file paths, and system calls in a monospace font (`monospace` on Android) inside a high-contrast code container with a one-tap **Copy** button.

### Design Tokens (`src/theme/tokens.ts`)
- **Dark Surface Hierarchy:**
  - `bg`: `#0D1117` (main canvas)
  - `surface`: `#161B22` (cards, tab bar)
  - `surfaceElevated`: `#1F2630` (code blocks, active rows)
  - `border`: `#30363D` (1px hairline dividers and card outlines)
  - `textPrimary`: `#F0F6FC`
  - `textSecondary`: `#8B949E`
  - `accent`: `#2F81F7` (primary interactive states, active tabs)
  - `success`: `#3FB950` (completed lessons, correct answers)
  - `warning`: `#D29922` (in-progress indicators, key cautions)
  - `danger`: `#F85149` (incorrect quiz answers, destructive actions)
- **Light Surface Hierarchy:**
  - `bg`: `#F6F8FA`, `surface`: `#FFFFFF`, `surfaceElevated`: `#EEF2F6`, `border`: `#D0D7DE`, `textPrimary`: `#1F2328`, `textSecondary`: `#57606A`, `accent`: `#0969DA`.
- **Spacing Scale:** `4, 8, 12, 16, 20, 24, 32` (8px grid).
- **Border Radius:** `8px` for cards and inputs, `6px` for badges and code blocks, `4px` for small tags.

---

## 4. Folder Structure

```text
/
├── CONTEXT.md
├── app.json
├── eas.json
├── package.json
├── tsconfig.json
├── app/                          # Expo Router screens
│   ├── _layout.tsx               # Root layout (DB init + ThemeProvider)
│   ├── (tabs)/
│   │   ├── _layout.tsx           # Bottom tab bar (Learn, Quiz, Cheat Sheet, Progress)
│   │   ├── index.tsx             # Track & Lesson Hub
│   │   ├── quiz.tsx              # Quick Quiz & Flashcard Hub
│   │   ├── cheatsheet.tsx        # Searchable CLI & Troubleshooting Reference
│   │   └── progress.tsx          # Study Progress & Settings (Theme, Reset)
│   ├── lesson/
│   │   └── [id].tsx              # Lesson Reader + Worked Examples
│   └── quiz/
│       └── [lessonId].tsx        # Interactive Quiz Runner for a specific lesson
└── src/
    ├── theme/
    │   ├── tokens.ts             # Color, typography, and spacing tokens
    │   └── ThemeContext.tsx      # Dark/Light theme provider
    ├── types/
    │   └── content.ts            # Strict TypeScript interfaces for lessons, quizzes, CLI
    ├── db/
    │   ├── database.ts           # expo-sqlite initialization & table migrations
    │   └── queries.ts            # CRUD helpers for progress, quiz scores, bookmarks
    ├── data/
    │   ├── tracks.ts             # Track metadata (OS, Networking, CLI, Helpdesk)
    │   ├── lessons/
    │   │   ├── index.ts          # Aggregated lesson registry
    │   │   └── os-basics.ts      # Seed Lesson 1: Operating Systems Basics
    │   └── cheatsheet.ts         # Seed Windows / macOS / Linux troubleshooting commands
    └── components/
        ├── Card.tsx              # Flat high-contrast bordered card
        ├── ComparisonTable.tsx   # Mobile-friendly horizontal-scroll or stacked table
        ├── WorkedExampleCard.tsx # Step-by-step expandable/step-through walkthrough
        ├── CommandBlock.tsx      # Monospace CLI block with Copy + Bookmark actions
        └── ProgressBar.tsx       # Flat horizontal progress indicator
```

---

## 5. TypeScript Data Schemas (`src/types/content.ts`)

Never hardcode lesson paragraphs or quiz questions inside React components. Every lesson must conform to this schema so new lessons can be added as pure data files:

```ts
export type TrackId = 'os' | 'networking' | 'cli' | 'helpdesk';

export interface Track {
  id: TrackId;
  title: string;
  subtitle: string;
  order: number;
}

export interface ConceptItem {
  term: string;
  explanation: string;
}

export interface ConceptSection {
  heading: string;
  intro?: string;
  items: ConceptItem[];
}

export interface ComparisonTableData {
  title?: string;
  headers: string[];
  rows: string[][];
}

export interface WorkedExampleStep {
  stepNumber: number;
  title: string;
  detail: string;
  layerTag?: string; // e.g., "User Space", "System Call", "Kernel Space", "Hardware"
}

export interface WorkedExample {
  id: string;
  title: string;
  scenario: string;
  steps: WorkedExampleStep[];
}

export interface QuizQuestion {
  id: string;
  prompt: string;
  options: string[];
  correctIndex: number;
  explanation: string;
}

export interface Lesson {
  id: string;
  trackId: TrackId;
  order: number;
  title: string;
  estimatedMinutes: number;
  whyItMatters: string;
  sections: ConceptSection[];
  comparisonTables?: ComparisonTableData[];
  workedExamples: WorkedExample[];
  quiz: QuizQuestion[];
}

export type OsPlatform = 'Windows' | 'Linux' | 'macOS' | 'Cross-Platform';

export interface CheatSheetCommand {
  id: string;
  platform: OsPlatform;
  category: 'Networking' | 'Processes' | 'Files & Permissions' | 'System Info';
  command: string;
  description: string;
  exampleUsage: string;
}
```

---

## 6. Local SQLite Database Schema (`src/db/database.ts`)

Initialize tables once on app startup inside `app/_layout.tsx` before rendering navigation:

```sql
CREATE TABLE IF NOT EXISTS lesson_progress (
  lesson_id TEXT PRIMARY KEY NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('not_started', 'in_progress', 'completed')),
  last_opened_at TEXT NOT NULL,
  completed_at TEXT
);

CREATE TABLE IF NOT EXISTS quiz_attempts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  lesson_id TEXT NOT NULL,
  score INTEGER NOT NULL,
  total INTEGER NOT NULL,
  completed_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS bookmarked_commands (
  command_id TEXT PRIMARY KEY NOT NULL,
  created_at TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS app_preferences (
  key TEXT PRIMARY KEY NOT NULL,
  value TEXT NOT NULL
);
```

---

## 7. Screen-by-Screen Functional Requirements

### Tab 1: Learn (`app/(tabs)/index.tsx`)
- Header showing overall study progress (e.g., `1 of 4 Lessons Completed`) with a flat `ProgressBar`.
- Filter chips by track: `All`, `OS Basics`, `Networking`, `CLI`, `Helpdesk`.
- Vertical list of lesson cards displaying:
  - Track tag, lesson title, estimated reading time, and status badge (`Not Started`, `In Progress`, `Completed`).
  - Best quiz score pill if attempted.
- Tapping a card navigates to `/lesson/[id]` and marks status as `in_progress` if it was `not_started`.

### Lesson Reader (`app/lesson/[id].tsx`)
- Clean, readable vertical scroll layout with generous line height (`22px–24px` for `15px` body text).
- Sections rendered in order:
  1. **Why This Matters** — Highlighted left-border callout card.
  2. **Core Concepts** — Structured cards with bold term headers and concise explanations.
  3. **Comparison Tables** — Clean bordered grid with horizontal scroll fallback on narrow phones so text never wraps awkwardly.
  4. **Worked Examples** — Interactive `WorkedExampleCard` where the user can tap **"Next Step"** to step through a scenario one stage at a time (or **"Show All Steps"** to read straight through), with layer tags (e.g., `User Space`, `System Call`, `Kernel Space`).
- Bottom action bar with two clear buttons:
  - **Mark as Completed** (toggles completion state in SQLite).
  - **Take Lesson Quiz** (navigates to `/quiz/[lessonId]`).

### Tab 2: Quiz Hub (`app/(tabs)/quiz.tsx`) & Quiz Runner (`app/quiz/[lessonId].tsx`)
- **Quiz Hub:** Lists available lesson quizzes with best score and last attempt date, plus a **"Quick Review (All Lessons)"** mode.
- **Quiz Runner:**
  - Displays 1 question at a time with a step indicator (`Question 2 of 5`).
  - Tapping an option immediately locks the selection, highlights correct (`success`) or incorrect (`danger`), and reveals the `explanation` card.
  - Final summary screen shows score percentage, saves attempt to `quiz_attempts`, and offers **Retry** or **Back to Lesson**.

### Tab 3: CLI Cheat Sheet (`app/(tabs)/cheatsheet.tsx`)
- Top search bar filtering by command name, description, or category in real time.
- Platform filter pills: `All`, `Windows`, `Linux`, `macOS`, `Bookmarked`.
- Each `CommandBlock` displays platform badge, category, monospace command, concise description, example usage, a **Copy** button (using `expo-clipboard` with brief "Copied" feedback), and a **Bookmark** star toggle saved to SQLite.

### Tab 4: Progress & Settings (`app/(tabs)/progress.tsx`)
- Summary stats grid: Lessons Completed, Average Quiz Score, Bookmarked Commands.
- Theme toggle: `Dark` / `Light` (saved in `app_preferences`).
- Danger zone: **Reset All Progress** button protected by a native confirmation `Alert.alert`.

---

## 8. Seed Content Blueprint (Lesson 1: Operating Systems Basics)

Populate `src/data/lessons/os-basics.ts` with this exact foundational content from the study notebook:

- **Lesson ID:** `os-basics`
- **Track:** `os`
- **Title:** `Operating Systems Basics`
- **Why This Matters:** Nearly every IT and networking ticket—from a sluggish workstation to a dropped server connection—comes down to how the operating system coordinates hardware and software. Understanding its core functions lets you trace problems to the right layer instead of guessing across Windows workstations, macOS endpoints, and Linux servers.
- **Section 1: The Operating System as a Resource Manager**
  - **User space:** Where user applications (web browsers, text editors, terminal emulators) and system libraries run with restricted permissions. If a program here crashes, it does not take down the entire machine.
  - **System Call Interface:** The controlled boundary between user space and kernel space. When an application needs hardware access—such as opening a file or a network socket—it must ask the OS through a system call.
  - **Kernel space:** The privileged core where the kernel runs with direct control over hardware (CPU, RAM, storage drives, and network interface cards).
- **Section 2: Core OS Functions in Action**
  - **Process management:** Schedules CPU time, manages multitasking, and handles starting or terminating processes.
  - **Memory management:** Allocates RAM to active processes, isolates each process's memory space, and swaps inactive data to disk when physical RAM fills up.
  - **Virtual file system:** Organizes data into files and directories, manages read/write permissions, and provides a consistent interface across storage types.
  - **Device drivers:** Translates generic OS commands into hardware-specific instructions for peripherals like printers, SSDs, and network cards.
  - **Network stack:** Implements communication protocols (such as TCP/IP) so applications can send and receive data across local networks and the internet.
- **Comparison Table: Enterprise OS Families**
  - `Windows` | `Corporate workstations and Active Directory environments` | `GUI, PowerShell, Command Prompt`
  - `macOS` | `Creative teams, developer laptops, and hybrid offices` | `GUI and Zsh terminal (Unix-based)`
  - `Linux` | `Production servers, network appliances, and cloud VMs` | `Command-line interface (Bash/SSH)`
- **Worked Example 1: Tracing What Happens When You Save a Configuration File**
  - Scenario: You edit a router configuration script in a text editor and click **Save**.
  - Steps:
    1. `[User Space]` The text editor prepares the updated file buffer in application memory and invokes a file-write library call.
    2. `[System Call]` The request crosses the System Call Interface (`write()` / Windows file I/O API) to request privileged disk access.
    3. `[Kernel Space]` The Virtual File System checks directory paths and write permissions for your user account.
    4. `[Kernel Space]` The storage device driver translates the write operation into hardware-level commands for the SSD or disk controller.
    5. `[Hardware]` The drive writes the blocks and returns confirmation back up through the kernel to the editor.
- **Quiz Questions:** Include 5 grounded multiple-choice questions testing privilege separation (user vs. kernel space), system calls, the 5 kernel functions, and enterprise OS administration interfaces.
- **Starter Cheat Sheet Seed (`src/data/cheatsheet.ts`):** Include 8–10 essential IT support commands across Windows (`ipconfig /all`, `ping`, `tracert`, `tasklist`, `netstat -ano`) and Linux/macOS (`ip a`, `ss -tulnp`, `ps aux`, `chmod`, `ping -c 4`).

---

## 9. AI Agent Workflow & Phased Build Plan

Execute this project in **strict vertical slices**. Complete and verify each phase before moving to the next:

1. **Phase 1 — Scaffold & Theme:**
   - Initialize Expo Router TypeScript project, configure `tsconfig.json` (`strict: true`), set up `src/theme/tokens.ts`, `ThemeContext.tsx`, and the 4-tab layout in `app/(tabs)/_layout.tsx`.
   - Verify: `npx tsc --noEmit` passes and tabs render cleanly in Expo Go on Android.
2. **Phase 2 — Database & Data Models:**
   - Implement `src/types/content.ts`, `src/db/database.ts`, `src/db/queries.ts`, and seed `src/data/lessons/os-basics.ts` + `src/data/cheatsheet.ts`.
   - Verify: App boots cleanly, tables initialize without SQLite errors, and seed data loads.
3. **Phase 3 — Learn Hub & Lesson Reader:**
   - Build `app/(tabs)/index.tsx`, `app/lesson/[id].tsx`, `ComparisonTable.tsx`, and interactive `WorkedExampleCard.tsx`.
   - Wire up `in_progress` and `completed` persistence in SQLite.
4. **Phase 4 — Quiz Engine:**
   - Build `app/(tabs)/quiz.tsx` and `app/quiz/[lessonId].tsx` with instant answer feedback, explanations, and score persistence.
5. **Phase 5 — Cheat Sheet, Progress & APK Config:**
   - Build `app/(tabs)/cheatsheet.tsx` (search, OS filters, copy, bookmarks) and `app/(tabs)/progress.tsx` (stats, theme toggle, reset confirmation).
   - Add `eas.json` with a `preview` profile configured with `"buildType": "apk"` for Android sideloading.

### Coding Standards for Every Prompt
- Keep components small, focused, and typed; avoid monolithic 500-line screen files.
- Handle empty states cleanly (e.g., "No bookmarked commands yet").
- Always run or check TypeScript types (`npx tsc --noEmit`) after edits.
- Never silently rewrite unrelated screens when modifying a single feature.
