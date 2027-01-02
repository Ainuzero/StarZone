# Handoff Star Zone v1.8.5

Repo: Ainuzero/StarZone, branch main. Godot 4.8, gl_compatibility, landscape 640x360.
Basis: v1.8.4. APK otomatis dari CI: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Perbaikan di v1.8.5
- Vignette dan senja ungu: `assets/shaders/hd25d_grade.gdshader`, dihubungkan di `scripts/planet/hd25d.gd`.
  Senja ungu menguat saat malam, vignette sedikit lebih kuat di malam.

## Belum dikerjakan
- Kemiringan dunia ala gambar referensi. Memiringkan atau memeras sprite merusak pixel art dan membuat
  posisi tabrakan tidak sejajar dengan gambar. Perlu uji di HP dan keputusan lebih lanjut.
- Bayangan, lampu obor, parallax dengan aset asli (lihat v1.8.4).

## Belum diuji
- Hasil CI untuk commit terbaru belum diperiksa.
- Uji di HP: vignette tidak menutupi HUD, senja ungu terlihat, performa tetap lancar.
- Nilai `TILT_Y` di v1.8.4 perlu disetel di HP.

## Ketentuan kerja
1. Riset, pelajari, kerjakan; jangan ulang dari nol. Bahasa Indonesia, ramah ponsel.
2. Ikuti PROMPT-lanjutan.md (LPC dan kredit, 4 arah, uji, sebut yang belum diuji, jangan tulis token ke repo).
3. Akhir kerja: preview, handoff, push, link APK, zip proyek lengkap, prompt artifact.
