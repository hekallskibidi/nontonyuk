# Kontrak API — TVMaze (diverifikasi dari https://www.tvmaze.com/api)
Contoh JSON = fixture ilustratif untuk test, bukan rekaman respons live.

## 1. Endpoint
| Path | Respons | Catatan resmi |
|---|---|---|
| GET /shows?page={n} | array<Show> | maks 250/halaman; page 0 = ID 0–250; 404 = akhir; cache API 24 jam |
| GET /search/shows?q={q} | array<{score, show}> | fuzzy, urut relevansi; URL-encode; array kosong bila nihil |
| GET /shows/{id} | Show | 404 bila tidak ada |
| GET /shows/{id}/episodes | array<Episode> | urut tayang; specials tidak termasuk default |
Opsional (tidak dipakai): GET /shows/{id}/images -> type poster/banner/background/typography/null.

## 2. Kebijakan
Rate limit API perlu dihormati; implementasi memetakan HTTP 429 sebagai ServerFailure dan belum menerapkan retry otomatis.
Cache edge 60 menit; gambar boleh di-cache permanen di klien. Lisensi CC BY-SA -> atribusi wajib.
User-Agent unik disarankan.

## 3. Null fallback
image null -> placeholder branded; rating.average null -> "Belum ada rating";
premiered/ended null -> tahun "—"/sembunyikan; runtime null -> sembunyikan durasi;
network/webChannel null -> "Jaringan tidak tersedia"; summary null -> "Ringkasan belum tersedia.";
genres [] -> sembunyikan chip. id/name selalu ada (name tetap di-guard).

## 3a. Rasio gambar
image.medium 210x295 (portrait ~2:3) untuk kartu; image.original untuk Detail.
Semua poster: AspectRatio(2/3) + BoxFit.cover + fallback branded.

## 4. Episode
id, name, season, number, airdate, airtime, runtime, rating.average, image, summary — semua kecuali id nullable.

## 5. Repository
```dart
abstract class ShowRepository {
  Future<CatalogResult> getCatalog({int page = 0});
  Future<List<ShowModel>> searchShows(String query);   // unwrap item['show']
  Future<ShowModel> getShowDetail(int id);
  Future<List<EpisodeModel>> getEpisodes(int showId);
}
```
Cache Hive/offline mode belum diimplementasikan. Katalog, pencarian, detail, dan episode menampilkan Failure saat jaringan gagal.

## 6. Parsing & Dio
Cast aman tanpa operator !; item search tanpa kunci 'show' dilewati.
baseUrl https://api.tvmaze.com; connectTimeout 10 dtk; receiveTimeout 15 dtk;
Accept application/json; User-Agent NontonYuk/1.0; LogInterceptor hanya debug; CancelToken per pencarian.
Uji yang saat ini tersedia: validator form dan HTML sanitizer. Fixture API tambahan belum disertakan.
