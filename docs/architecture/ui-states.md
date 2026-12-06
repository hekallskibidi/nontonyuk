# Spesifikasi UI State — NontonYuk v2.3.2
Wireframe: docs/wireframe/states.svg (5 panel). Token Full Dark; tombol solid.

| State | Pemicu | Tampilan | Aksi |
|---|---|---|---|
| Loading | request berjalan | skeleton dimensi = komponen final (poster 2:3, bar teks) | — |
| Error | Failure jaringan/server/parse | ikon + pesan Indonesia ringkas | "Coba lagi" (solid HotPink) |
| Empty search | hasil 0 | ikon + "Tidak ada hasil untuk 'q'" + saran | "Hapus filter" (ghost) |
| Empty watchlist | dokumen 0 | ikon bookmark + "Watchlist masih kosong" | "Jelajahi serial" -> tab Home |
| Missing poster | image null | placeholder branded 2:3 (play mark + wordmark muted) | — |

Fallback teks: "Belum ada rating", "Ringkasan belum tersedia.", tahun "—".
Aturan: warna tidak berdiri sendiri; target sentuh >= 44dp; transisi 150–200 ms tanpa layout shift.
