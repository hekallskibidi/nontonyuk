# Git Workflow - NontonYuk

## Branch Strategy

- main: stable version untuk pengumpulan dan rilis.
- develop: integrasi dan pengujian fitur.
- feature/<name>: pengembangan fitur baru.
- fix/<name>: perbaikan bug.
- docs/<name>: perubahan dokumentasi.

## Development Workflow

1. Update branch develop.
2. Buat branch baru dari develop.
3. Implementasikan perubahan.
4. Jalankan flutter analyze dan flutter test.
5. Commit perubahan dengan pesan yang jelas.
6. Push branch ke GitHub.
7. Buat Pull Request menuju develop.
8. Setelah pengujian final, gabungkan develop ke main.

## Commit Convention

- feat: fitur baru.
- fix: perbaikan bug.
- docs: dokumentasi.
- refactor: perbaikan struktur kode.
- test: perubahan pengujian.
- chore: konfigurasi dan pemeliharaan proyek.
