# Rancangan Bot Slot dengan Prioritas (Polyester)

Status: rancangan. Belum diverifikasi terhadap kode proyek `polyester-bot`.

## Tujuan
- Memutar saldo secepat mungkin untuk memaksimalkan volume.
- Kerugian kecil per putaran diterima, asalkan rasio kerugian terhadap volume tetap kecil.

## Parameter default (asumsi, perlu dicek ulang)
| Parameter | Nilai default | Catatan |
|---|---|---|
| Jumlah slot (N) | 4 | Saldo bebas dibagi 4 |
| Saldo bebas yang dipakai | 75% | Mengikuti funds-wait 0.75 (belum diverifikasi) |
| Sumber kandidat | Scanner LIVE_SCAN | Top trend dan top gainer, LIVE_TOP_TREND = LIVE_TOP_GAIN = 5 |
| Target jual | Harga beli + 12 bps | Mengikuti MIN_PROFIT_BPS = 2 (belum diverifikasi) |
| Mode | Dry-run | Order live hanya aktif jika diaktifkan eksplisit |

## Alur
1. Scanner menghasilkan daftar kandidat berurutan dari skor tertinggi.
2. Setiap slot kosong mengambil kandidat teratas yang belum dipegang slot lain dan lolos filter.
3. Slot membeli dengan modal `saldo bebas × 75% / N`.
4. Setelah beli terisi, pasang order jual di harga beli + 12 bps.
5. Setelah jual terisi, slot kembali kosong dan langsung diisi kandidat berikutnya.
6. Order yang tertahan lama (stuck) ditangani sesuai logika yang sudah ada di bot.

## Pengaman
- Batas jumlah transaksi per hari dan batas kerugian harian.
- Saldo yang tidak cukup untuk minimum order exchange dilewati, tidak dipaksakan.
- Log setiap keputusan slot: kandidat, harga, dan alasan lolos atau ditolak.

## Langkah pemasangan di mesin kamu
- Perubahan harus diterapkan pada `D:\polyester-bot\` (salinan yang dijalankan bot), bukan salinan workspace.
- Setelah perubahan, restart bot dan cek log untuk memastikan perubahan berlaku.

## Yang belum dipastikan
- Nilai MIN_PROFIT_BPS, funds-wait, dan MAX_PER_TRADE dari memori, belum dicocokkan dengan file asli.
- Minimum nilai order dan fee per pair perlu dicek di exchange.
