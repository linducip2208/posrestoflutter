# AI Asset — Video Promosi POS Resto

Status: **BERHASIL** ✅

## File output
- Path: `marketing/posresto_promo.mp4` (HANYA di `marketing/`, TIDAK di `assets/` agar APK tidak membengkak)
- Ukuran: 448.956 byte (~439 KB) — jauh di bawah batas 25 MB, tanpa perlu kompresi ulang
- Validasi: header MP4 valid (`ftyp`/`isom`), metadata server: H.264 MP4, 512×320, 33 frame @ 10 fps, durasi 3,3 dtk

## Model lokal (tanpa unduhan, tanpa cloud)
- ComfyUI lokal: `http://127.0.0.1:8188`
- Diffusion: `D:\ComfyUI\models\diffusion_models\wan2.1_t2v_1.3B_fp16.safetensors` (Wan 2.1 T2V 1.3B, `base_precision=bf16`)
- Text encoder: `D:\ComfyUI\models\text_encoders\umt5-xxl-enc-fp8_e4m3fn.safetensors` (via `LoadWanVideoT5TextEncoder`, `precision=bf16`)
- VAE: `D:\ComfyUI\models\vae\wan_2.1_vae.safetensors` (via `WanVideoVAELoader`, `precision=bf16`)

## Prompt
- Positif: `warm modern indonesian restaurant interior, cozy wooden tables with delicious dishes, busy open kitchen with chefs cooking over fire, friendly waiter serving food to guests, cashier counter with point of sale screen, smooth slow cinematic camera pan, warm lighting, photorealistic, high quality, no text`
- Negatif: `text, watermark, logo, subtitle, blurry, deformed, distorted face, low quality, ugly, cartoon`
- Catatan: video bebas teks sesuai batasan (tanpa teks di dalam video).

## Parameter render
- Resolusi: 512×320 (`WanVideoEmptyEmbeds`, `num_frames=33`)
- Frame/fps: 33 frame @ 10 fps → durasi 3,3 detik
- Sampler: `WanVideoSampler`, `steps=10`, `cfg=6.0`, `shift=5.0`, `scheduler=unipc`, `seed=42`
- Decode: `WanVideoDecode` (tanpa tiling) → `VHS_VideoCombine` (`video/h264-mp4`, `filename_prefix=posresto_promo`)
- Durasi render: ±60 detik di RTX 4060 Laptop (prompt_id `ad0f94f8-…`, ComfyUI job #188)

## Riwayat percobaan
1. Percobaan #1 — GAGAL di node `WanVideoVAELoader`: `loadmodel() missing 1 required positional argument: 'precision'`
   (argumen `precision` wajib di implementasi walau terdaftar opsional di `/object_info`).
2. Percobaan #2 — BERHASIL setelah menambah `"precision": "bf16"` pada `WanVideoVAELoader`. Tidak perlu percobaan #3.

## Workflow JSON ringkas
Nodes: `1 WanVideoModelLoader → 2 LoadWanVideoT5TextEncoder → 3 WanVideoVAELoader → 4 WanVideoTextEncode → 5 WanVideoEmptyEmbeds → 6 WanVideoSampler → 7 WanVideoDecode → 8 VHS_VideoCombine`. Detail penuh tersimpan di riwayat ComfyUI (`history/ad0f94f8-1f3d-427f-9182-c5513595b073`).

## Batasan repo
- Tidak ada file video di `assets/`; tidak ada perubahan kode Dart.
