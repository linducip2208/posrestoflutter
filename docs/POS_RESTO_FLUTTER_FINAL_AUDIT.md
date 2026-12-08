# POS RESTO FLUTTER — Final Audit v4.00

Tanggal: 2026-12-08. Repo: `posrestoflutter` @ v4.00. Backend: `posresto` + patch compat.
Metode: baca source penuh + uji otomatis + kontrak backend aktual. Tanpa angka karangan.

## Ringkasan temuan per area (A–O)

| # | Area | Implementasi existing | Defek ditemukan | Status |
|---|---|---|---|---|
| A | Auth | Login/logout/auto-login, secure storage, 401 expire, role gating | — | OK |
| B | Outlet | Seleksi, isolasi query, cache outlet-aware | — | OK |
| C | POS | Kategori, foto, search, barcode, varian, diskon, catatan | Modifier tanpa UI (hanya model) | DIPERBAIKI v4.00: picker modifier resmi + merge `/resto/menu` |
| D | Order | Dine-in/takeaway/delivery/online, meja, open-bill, hold, refund | Split bill tanpa UI (endpoint ada) | DIPERBAIKI v4.00: UI split + bayar struk anak |
| E | Meja | Denah, status, manual fallback | Pindah meja tanpa UI (endpoint sesi ada) | DIPERBAIKI v4.00: transfer sesi + `session_id` di `/tables` |
| F | KDS | Tiket, status new/cooking/ready/served, polling | Tanpa filter stasiun | DITUNDA JUJUR: endpoint `/resto/kitchen/*` ada, UI pakai `/orders` |
| G | Payment | Tunai/split/partial/kembalian, breakdown kas bersih | Breakdown hitung bruto + status tak difilter | DIPERBAIKI v4.00: filter sukses + kurangi kembalian |
| H | Printer | BT 58/80mm, struk + tiket dapur, reprint, antrean gagal | — (fisik NOT VERIFIED) | OK, blokir hardware eksplisit |
| I | Inventory | Produk, bahan, resep, opname, mutasi, alert | Kontrak purchases pecah (`total_cost`/`name`/`trend`) | DIPERBAIKI v4.00: mapping `total_amount`/`supplier_name`/outstanding |
| J | Purchasing | Supplier + PO + terima/batal | — | OK |
| K/L | Finansial | Omzet/avg/top/transaksi | Tanpa P&L/BEP/simulasi; `finance.net` campur pajak | DIPERBAIKI v4.00: layar Finansial & BEP dari `/reports/intelligence` |
| M | User | Peran + shift + (absensi disembunyikan) | — | OK |
| N | Offline | SQLite v7, queue, idempotensi, backoff | Cache bayar global; antrean lintas user/outlet; fingerprint tanpa outlet | DIPERBAIKI v4.00: scope user/outlet, hapus cache saat logout |
| O | Settings | Profil, logo, struk, pajak, bahasa, printer | — | OK |

## Defek finansial (audit §08, terverifikasi di kode)
- D1 purchases pecah → diperbaiki (mapping + outstanding dari `by_status`).
- D3 kembalian dihitung omzet → diperbaiki (`netAmount`, filter status sukses).
- D5/D6 service/tip/deposit tak diparse → diperbaiki (field ditambah di `Order`).
- D8 belanja ≠ HPP → layar BEP pakai `cogs` jurnal + label jujur.
- D10 `finance.net` campur pajak → P&L pakai `intelligence.summary`, bukan `/reports/finance`.
- D2/D4/D7/D9/D11 → definisi didokumentasikan di layar + laporan ini (bukan angka palsu).

## Keamanan (§11)
- Token secure storage, 401 debounce+expire, isolasi query outlet, tanpa secret di repo,
  manifest minimal, HTTPS produksi. Detail: `docs/POS_RESTO_SECURITY_AUDIT.md`.

## Blokir eksternal (jujur, bukan skor 100 palsu)
- Perangkat printer fisik + perangkat Android fisik: NOT VERIFIED.
- Backend produksi belum diuji dari sesi ini.
- Filter stasiun KDS di UI (endpoint tersedia).

## Keputusan
Semua acceptance criteria yang dapat diverifikasi otomatis **lulus**.
Skor per fitur: `docs/POS_RESTO_FLUTTER_FEATURE_MATRIX.md`.
