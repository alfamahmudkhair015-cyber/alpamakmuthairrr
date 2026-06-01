# desa_wisata

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Demo admin credentials and hidden registration

This project includes a demo-safe admin flow for showing admin features
without exposing a public registration endpoint.

- Default seeded admin: set `ADMIN_EMAIL` and `ADMIN_PASSWORD` in `backend/.env`.
- Hidden admin registration: the backend exposes `POST /api/auth/admin/register`.
  The request body must include `secret` matching `ADMIN_SECRET` from `.env`.

Example request (curl):

```bash
curl -X POST http://localhost:3001/api/auth/admin/register \
	-H "Content-Type: application/json" \
	-d '{"name":"Demo Admin","email":"admin@arunika.com","password":"secret123","secret":"admin_secret_demo_2026"}'
```

In-app hidden registration: on the admin login screen long-press the footer
text to open a hidden admin registration dialog (for demo only).

Keep `ADMIN_SECRET` private and do not ship production secrets in public repos.
