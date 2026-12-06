# AGENTS.md

Compact agent guidance for this repository. Only keep facts an agent would plausibly miss; prefer verifiable sources over prose.

## Project shape

- Backend: ASP.NET Core (.NET 10) solution in `Backend/MedLink_Backend` (projects: MedLink.Presentation, MedLink.Application, MedLink.Domain, MedLink.Infrastructure).
- Frontend: Next.js 16.4.2 (App Router, React 19, Turbopack) in `Frontend/medlink-frontend`.
- Backend: run with `dotnet run --project MedLink.Presentation --launch-profile https` (repo root) → API on `https://localhost:7048/api`. Requires Redis on `127.0.0.1:6379`.
- Frontend: `npm run dev` in `Frontend/medlink-frontend` → `http://localhost:3000`. `NEXT_PUBLIC_API_URL` in `Frontend/medlink-frontend/.env.local` must match the running backend port (currently `https://localhost:7048/api`).

## Commands

- Frontend lint: `npm run lint` in `Frontend/medlink-frontend`.
- Frontend build: `npm run build` in `Frontend/medlink-frontend`. First run can exit 1 on a benign Next.js SecurityFatalError; re-run to get exit 0. Known pre-existing failure: prerendering `/provider/[providerId]` (`useParams()` in a Client Component outside `<Suspense>`) — unrelated to admin work.
- Backend: `dotnet build` from `Backend/MedLink_Backend`.

## Gotchas

- Enums are serialized as integers: `VerificationStatus` → 0 = Approved, 1 = Pending, 2 = Rejected; `ProviderType` → 0 = Lab, 1 = Hospital, 2 = Clinic. Frontend must map numbers to labels.
- Provider request lists are cached via Redis-backed `ICacheService` (`Get_ProviderRequest_pageNum:*`). Cache keys are stored with the configured instance prefix (`RedisCacheInstance`), while invalidation scans the raw pattern — invalidation can therefore miss and serve stale lists. Any accept/reject refresh may need backend handling to show fresh data.
- `licenseImageUrl` is stored with Windows separators (`ProviderLicenses\<guid>.png`); normalize `\` → `/` before using it as a URL.
- API base comes from `API_BASE_URL` in `Frontend/medlink-frontend/api/axios.js` (fallback `https://localhost:44302/api`); pages resolve the current origin via `resolveApiOrigin()`.

## Working agreements

- Do not commit or push unless explicitly asked.
- Do not change backend code unless absolutely necessary; explain first if a backend change is required.

## Agent notes

- The bundled Next.js is newer than training data with breaking changes; read the docs in `node_modules/next/dist/docs/` before writing Next.js code, and honor the deprecation notices there.
- Foreground shell commands on this machine can hang/timeout silently; prefer background shells or script files for long-running commands.
- In the browser tool, use DOM queries via `browser.evaluate` for content hidden behind collapsed a11y snapshots; programmatic `.click()` via evaluate often works when snapshot clicks fail.

## Instructions sources

- `Frontend/medlink-frontend/AGENTS.md` contains blocks managed by `next dev` (`<!-- BEGIN:nextjs-agent-rules -->` …) that re-add themselves; do not edit them by hand.
