# Application (3-Tier Web App)

The FixWheel application lives in the **`web/`** directory — a Next.js frontend + API tier backed by Supabase PostgreSQL.

| Tier | Technology | Location |
|------|------------|----------|
| Frontend | Next.js 16, React 19, Tailwind CSS | `web/components/`, `web/app/` |
| Backend API | Next.js Route Handlers | `web/app/api/` |
| Database | PostgreSQL (Supabase) | External — configured via `DATABASE_URL` |

See [web/README.md](../web/README.md) and [DATABASE_SETUP.md](../DATABASE_SETUP.md) for local development.
