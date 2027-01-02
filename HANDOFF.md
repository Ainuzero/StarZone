# Handoff Star Zone

Repo `Ainuzero/StarZone`, hanya branch `main`. Godot 4.8, GDScript, gl_compatibility, landscape 640x360.
APK uji: https://github.com/Ainuzero/StarZone/releases/download/latest/StarZone-test.apk

## Kondisi
- Kamera permainan HD-2D (`scripts/camera/`, autoload `HD2D`). Gameplay tetap dihitung di bidang 2D.
- Editor kapal juga HD-2D: ketuk/geser diproyeksikan lewat `screen_to_plan` di `hd2d_ship.gd`.
- Detail rilis lama ada di `trash/` (HANDOFF-v*.md, HANDOFF-HD2D.md).

## Aturan kerja
- Bahasa Indonesia. Riset, pelajari, kerjakan. Kerjakan langsung di `main`.
- File yang sudah usang atau tidak dipakai **langsung dipindahkan ke `trash/`** dengan path aslinya.
- Satu handoff saja (file ini): perbarui, jangan buat `HANDOFF-vX.md` baru.
- Cek pemakaian dulu sebelum memindahkan (banyak aset dimuat lewat path berformat `%s`).
- Art karakter Universal LPC; kredit dan lisensi wajib tetap ada. Hanya NPC dewasa.
- Uji impor tanpa ERROR, pastikan CI hijau, lalu berikan link APK. Jangan tulis token ke repo.

## Berikutnya
- Uji di HP: kecerahan interior, performa saat zoom jauh, urutan gambar di pintu dan dinding.
