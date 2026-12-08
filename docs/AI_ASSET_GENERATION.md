# AI Asset Generation (ComfyUI lokal — FINALIZATION v3.00)

Lingkungan: ComfyUI `http://127.0.0.1:8188` v0.43.0, GPU RTX 4060 Laptop 8GB, PyTorch 2.14 cu126.
Checkpoints di disk: `v1-5-pruned-emaonly.safetensors` (4.27 GB). Daftar object_info menyebut SDXL (`DreamShaperXL`, `Juggernaut-XL`, `RealVisXL`, `sdxl_lightning`) tetapi **file tidak ada di `models/checkpoints`** — tidak dipakai. WAN: `wan2.1_t2v_1.3B_fp16` + `vae/wan_2.1_vae` + `umt5-xxl-enc-fp8` tersedia, tidak dipakai untuk build (video hanya marketing, di luar APK).

Workflow: `CheckpointLoaderSimple → CLIPTextEncode(+/-) → EmptyLatentImage → KSampler(euler_ancestral, 28 step, cfg 7) → VAEDecode → SaveImage`. Script: `gen_asset.py` (temp). Prompt dan seed tercatat di bawah.

## Hasil SD1.5 (768px, 1024px icon)
| File output | Prompt inti | Seed | Ukuran | Validasi |
|---|---|---|---|---|
| `posresto_logo_00001_.png` | minimalist restaurant logo fork+flame navy/orange flat vector white bg, no text | 101 | 315 KB | **DITOLAK** — artefak teks kacau ("IPESMMIIL"), komposisi tersebar, tidak layak brand |
| `posresto_icon_00001_.png` | app icon rounded square fork+spoon navy/orange flat minimal no text | 202 | 1.45 MB | **DITOLAK** — bentuk sendok/garpu cacat, tidak kontras konsisten |
| `posresto_splash_00001_.png` | restaurant splash dark navy ambient bokeh empty table no text no people | 303 | 1.1 MB | **DITOLAK** — piring melayang, tidak premium |
| `posresto_cat_food_00001_.png` | nasi goreng with fried egg top view food photography | 404 | 695 KB | **DITERIMA bersyarat** — ilustrasi kategori/demo saja |
| `posresto_cat_drink_00001_.png` | iced tea coffee juice product photography | 505 | 502 KB | **DITERIMA bersyarat** — ilustrasi saja |
| `posresto_cat_dessert_00001_.png` | chocolate cake + ice cream food photography | 606 | 521 KB | **DITERIMA bersyarat** — ilustrasi saja |

Prinsip: aset AI **bukan foto menu merchant**; hanya ilustrasi/onboarding/placeholder kategori/demo.

## Aset final di repo (bukan AI foto)
- `assets/logo.png` (1024×320) dan `assets/app_icon.png` (1024×1024): digambar ulang lokal via PIL (vektor-flat: navy `#1D4ED8`/`#2563EB` + orange `#F59E0B`, garpu/sendok minimal, wordmark "POS Resto"). Alasan: model SD1.5 tanpa training logo tidak mampu menghasilkan wordmark bersih; aset vektor lokal lebih tajam, kecil, dan konsisten dengan `AppColors`. Logo lama "POSRetail" dihapus dari brand.
- `assets/ai/cat_food.webp` (33 KB), `cat_drink.webp` (22 KB), `cat_dessert.webp` (25 KB): hasil AI di atas setelah thumbnail 768px + WebP q72. Hanya ilustrasi kategori.

## Yang tidak dibuat
Video promosi WAN: model tersedia tetapi prioritas aset statis dulu; durasi/render dan ukuran APK menjadi pertimbangan — ditunda sebagai aset marketing terpisah (`assets/marketing/`, belum ada).
