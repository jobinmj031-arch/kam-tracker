# KAM Activity Tracker

A professional Key Account Manager activity tracking system built with Next.js, Supabase, and TailwindCSS.

## Features

- **Dashboard** — Real-time stats: total, completed, pending, delayed, due today
- **Client Management** — Full CRUD with timeline view per client
- **Task Tracking** — Filter by client, owner, priority, status, category, date range
- **Auto Delay Detection** — Tasks past due date are automatically marked Delayed
- **Weekly Summary** — Bar charts + client activity breakdown
- **Reports** — Download CSV/Excel: task list, weekly summary, client activity
- **Sample Data** — One-click seed with 3 clients, 10 realistic tasks

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Next.js 14 (App Router) |
| Styling | TailwindCSS |
| Database | Supabase (PostgreSQL) |
| Charts | Recharts |
| Export | SheetJS (xlsx) |

---

## Quick Start

### 1. Create Supabase Project

1. Go to [supabase.com](https://supabase.com) → **New Project**
2. Choose a name, password, and region (pick the closest to you)
3. Wait ~2 minutes for setup to complete

### 2. Run Database Schema

1. In your Supabase dashboard → **SQL Editor**
2. Click **New Query**
3. Paste the contents of `supabase-schema.sql`
4. Click **Run** ▶

This creates:
- `clients` table with all required fields
- `tasks` table with `jira_ticket_number` field
- Row Level Security policies
- Performance indexes
- Auto-update triggers

### 3. Get API Keys

In Supabase dashboard → **Settings** → **API**:
- Copy **Project URL**
- Copy **anon / public** key

### 4. Configure Environment

```bash
cp .env.local.example .env.local
```

Edit `.env.local`:
```
NEXT_PUBLIC_SUPABASE_URL=https://your-project-id.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key-here
```

### 5. Install & Run

```bash
npm install
npm run dev
```

Open [http://localhost:3000](http://localhost:3000)

### 6. Load Sample Data

Go to **Settings** → click **Insert Sample Data** to populate:
- 3 clients: Acme Gaming, FinTech Pro, HealthSync
- 10 tasks with Jira tickets (JIRA-1023, JIRA-1150, etc.)

---

## Deployment to Vercel

### Option A: Vercel CLI

```bash
npm install -g vercel
vercel --prod
```

When prompted, add environment variables:
- `NEXT_PUBLIC_SUPABASE_URL`
- `NEXT_PUBLIC_SUPABASE_ANON_KEY`

### Option B: GitHub + Vercel Dashboard

1. Push code to GitHub
2. Go to [vercel.com](https://vercel.com) → **Import Project**
3. Select your repository
4. Add environment variables in the Vercel UI
5. Click **Deploy**

---

## Folder Structure

```
kam-tracker/
├── src/
│   ├── app/
│   │   ├── layout.tsx          # Root layout
│   │   ├── page.tsx            # Redirect to /dashboard
│   │   ├── globals.css         # Global styles
│   │   ├── dashboard/          # Dashboard page
│   │   ├── clients/            # Client list + detail pages
│   │   │   └── [id]/           # Individual client view + timeline
│   │   ├── tasks/              # Tasks with filtering
│   │   ├── weekly/             # Weekly summary + charts
│   │   ├── reports/            # CSV/Excel exports
│   │   └── settings/           # Config + sample data
│   ├── components/
│   │   ├── layout/
│   │   │   ├── Sidebar.tsx     # Navigation sidebar
│   │   │   └── AppLayout.tsx   # Main layout wrapper
│   │   ├── ui/
│   │   │   └── index.tsx       # All UI primitives
│   │   ├── TaskForm.tsx        # Create/edit task modal
│   │   ├── TaskTable.tsx       # Sortable task table
│   │   └── ClientForm.tsx      # Create/edit client modal
│   ├── lib/
│   │   ├── supabase.ts         # Supabase client
│   │   └── utils.ts            # Helpers, constants, colors
│   └── types/
│       └── index.ts            # TypeScript types
├── supabase-schema.sql         # Database schema (run this first!)
├── .env.local.example          # Environment template
├── tailwind.config.js
├── next.config.js
└── package.json
```

---

## Database Schema

### `clients` table

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| name | text | Client name |
| project_name | text | Project name |
| industry | text | Industry vertical |
| region | text | Geographic region |
| timezone | text | Client timezone |
| start_date | date | Engagement start |
| account_owner | text | KAM name |
| status | text | Active / On Hold / Closed |
| created_at | timestamptz | Auto-set |
| updated_at | timestamptz | Auto-updated |

### `tasks` table

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| date | date | Task date |
| client_id | uuid | FK → clients.id |
| project | text | Project name |
| title | text | Task title |
| detailed_update | text | Notes/description |
| category | text | Tech Issue, Meeting, etc. |
| priority | text | High / Medium / Low |
| owner | text | Assignee |
| status | text | Pending / In Progress / etc. |
| expected_completion_date | date | Due date |
| follow_up_date | date | Follow-up reminder |
| jira_ticket_number | text | e.g. JIRA-1023 |
| tags | text[] | Array of tags |
| created_at | timestamptz | Auto-set |
| updated_at | timestamptz | Auto-updated |

---

## Delayed Task Logic

Tasks are automatically shown as **Delayed** when:

```
expected_completion_date < today AND status != 'Completed'
```

This is computed client-side in `getEffectiveStatus()` — no database writes needed. The visual indicator updates in real time.

---

## Key Workflows

**Add a task in under 10 seconds:**
1. Click **New Task** button (top right of any page)
2. Select client → enter title → click **Create Task**

**Find delayed tasks:**
- Dashboard shows delayed count instantly
- Tasks page → filter by Status = Delayed

**Weekly report:**
- Navigate to **Weekly Summary** for automatic calculations
- Or go to **Reports** → download as CSV/Excel

---

## Environment Variables

| Variable | Required | Description |
|----------|----------|-------------|
| NEXT_PUBLIC_SUPABASE_URL | ✅ | Your Supabase project URL |
| NEXT_PUBLIC_SUPABASE_ANON_KEY | ✅ | Your Supabase anon/public key |
