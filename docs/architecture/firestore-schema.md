# Skema & Keamanan Firestore — NontonYuk v2.3.2
Status rules: USULAN. Belum di-deploy, belum diuji.

## 1. Path & identitas
`users/{uid}/watchlist/{showDocId}` — wildcard path bernama **showDocId** (string).
Field `showId` bertipe **string** dan WAJIB sama dengan showDocId.
TVMaze memberi id integer; konversi dilakukan di klien.

## 2. Field (11 field wajib hadir; metadata kosong = null eksplisit)
| Field | Tipe | Batasan |
|---|---|---|
| showId | string | 1..20 karakter; == showDocId; immutable saat update |
| name | string | 1..300 |
| imageUrl | string? | <= 2048 |
| genres | list | <= 30 entri |
| summary | string? | <= 20000 (HTML mentah; disanitasi saat render) |
| premiered | string? | <= 32 ("YYYY-MM-DD") |
| rating | number? | bila ada: numerik, 0 <= rating <= 10 |
| status | string | to_watch / watching / completed |
| note | string | <= 2000 (UI 500) |
| createdAt | timestamp | serverTimestamp(); immutable |
| updatedAt | timestamp | serverTimestamp() setiap create & update |

## 3. Kontrak klien (wajib konsisten dengan rules)
1. `showId = show.id.toString()`; docId = showId; `set(showId, data)`.
2. toJson() selalu menulis 11 field; metadata kosong dikirim null eksplisit.
3. create: createdAt = updatedAt = FieldValue.serverTimestamp().
4. update: sertakan updatedAt = serverTimestamp(); JANGAN ubah showId/createdAt.
5. Baca kembali ke API: `int.tryParse(showId)`; bila null, lewati record + log (tanpa crash).
6. rating dikirim apa adanya dari rating.average (0..10) atau null.

## 4. Query
snapshots() orderBy createdAt desc pada path UID aktif; filter status di klien;
statistik akun dari stream yang sama. createdAt bisa null sesaat pada pending write lokal — UI toleran.

## 5. Rules
Lihat firestore.rules (root). Penegakan: owner-only; exact key set; type checks null-tolerant;
showId == showDocId; status enum; note <= 2000; rating 0..10; create timestamps == request.time;
update showId & createdAt immutable + updatedAt == request.time; default deny path lain.
Batasan jujur: rules tidak memvalidasi tipe tiap elemen list genres.

## 6. Deploy (belum dilakukan)
Console -> Firestore -> Rules -> tempel -> Publish; atau
`npm i -g firebase-tools; firebase login; firebase init firestore; firebase deploy --only firestore:rules`

## 7. Verifikasi wajib saat implementasi
1. Isolasi 2 akun (baca silang -> permission-denied). 2. Tanpa login -> ditolak.
3. Field kurang/ekstra -> ditolak. 4. status di luar enum -> ditolak. 5. note > 2000 -> ditolak.
6. rating -1 / 11 / string -> ditolak; null -> diterima.
7. **showId != showDocId -> ditolak** (create dan update).
8. update mengubah createdAt -> ditolak; updatedAt bukan server time -> ditolak.
9. update valid -> updatedAt berubah.
