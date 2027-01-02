# Handoff Star Zone v1.8.3

Repo: Ainuzero/StarZone, branch main. Godot 4.8, gl_compatibility, landscape 640x360.
Basis: v1.8.2. APK otomatis dari CI: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Perbaikan di v1.8.3
- Sinar cahaya (`assets/shaders/hd25d_rays.gdshader`), dihubungkan di `scripts/planet/hd25d.gd`.
  Kekuatannya mengikuti siang-malam: 0.04 di malam, sampai sekitar 0.20 di siang.

## Belum dikerjakan (perlu keputusan)
- Kamera 3/4 top-down: bertentangan dengan PROJECT_CONTEXT.md ("NOT full isometric", "jangan shear/rotate
  seluruh dunia"). Perlu keputusan pemilik proyek sebelum dikerjakan.
- Bayangan: belum ada. Rencana: bayangan bulat di bawah rumah dan benda.
- Lampu obor dan lampu jalan: belum ada. Rencana: tambah PointLight2D di grup `warm_light`.
- Parallax dengan aset pixel art asli: belum ada.

## Belum diuji
- Hasil CI untuk commit terbaru belum diperiksa.
- Uji di HP: sinar cahaya terlihat, tidak menutupi HUD, performa tetap lancar.
- Kabut v1.8.2 (SCREEN_UV) dan dialog Masuk/Batal dari v1.8.1.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebut yang belum diuji, jangan tulis token ke repo).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact.
