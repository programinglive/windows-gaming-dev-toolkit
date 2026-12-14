# Berkontribusi ke Windows Gaming + Development Toolkit

Terima kasih sudah ingin berkontribusi. Repo ini berisi script PowerShell yang dapat diaudit dan di-rollback untuk PC Windows yang dipakai untuk coding dan gaming — kontribusi baru harus mengikuti prinsip keselamatan yang sama.

## Prinsip kontribusi

- Jalankan audit read-only dulu (`.\scripts\Audit-Windows.ps1`), baca hasilnya, lalu terapkan hanya perubahan yang relevan.
- Semua perubahan yang menyentuh service, startup, atau scheduled task wajib menyimpan backup state lokal dan bisa di-rollback (`.\scripts\Restore-Profile.ps1 -Latest -Apply`).
- Tanpa pola `irm | iex`; tanpa menonaktifkan Defender, Windows Update, firewall, atau fitur keamanan inti secara default.
- Tweak GPU dan virtual display tetap opsional dan terpisah dari perbaikan utama.

## Mulai berkontribusi

1. Clone repo ini.
2. Buka PowerShell atau Windows Terminal sebagai Administrator.
3. Jalankan `Set-ExecutionPolicy -Scope Process Bypass`, lalu `.\Start-Toolkit.ps1` untuk mencoba toolkit, atau `.\scripts\Audit-Windows.ps1` untuk audit tanpa mengubah sistem.
4. Baca dokumen yang ada sebelum menulis script baru: [`docs/migration.md`](./docs/migration.md), [`docs/current-pc-findings.md`](./docs/current-pc-findings.md), dan [`docs/debloat-review.md`](./docs/debloat-review.md).

## Validasi

- CI workflow **PowerShell validation** mem-parse semua script di `windows-latest` pada setiap push dan pull request.
- Jalankan locally sebelum PR: `./tests/Test-Syntax.ps1`.
- Hasil audit masuk ke `reports/` dan tidak dilacak Git karena dapat memuat nama perangkat atau path lokal — jangan commit hasil audit mentah.

## Standar script

- Gunakan parameter eksplisit (`-Days`, `-DriveLetter`, `-Profile`, `-Apply`, `-CreateRestorePoint`) dan pesan yang menjelaskan apa yang akan berubah.
- Pisahkan fakta log dari hipotesis, seperti yang sudah dilakukan di `docs/current-pc-findings.md`.
- Pertahankan perilaku default yang aman: perubahan destruktif harus opt-in.

## Branch dan commit

- Branch dari `main` dengan format `feature/…`, `fix/…`, atau `docs/…`.
- Follow [Conventional Commits](https://www.conventionalcommits.org/): `feat: …`, `fix: …`, `docs: …`.
- Push branch lalu buka pull request ke `main`; CI akan memverifikasi syntax.

## Pull request

- Jalankan `./tests/Test-Syntax.ps1` sebelum requesting review.
- Jelaskan masalah yang memotivasi perubahan (tanpa data pribadi) dan cara memverifikasinya.
- Sertakan hasil audit sebelum/sesudah bila perubahan menyentuh sistem.

## Lisensi

Kontribusi dilisensikan di bawah [MIT License](./LICENSE).