# nix-server

Entry point: `flake.nix` → `modules/machines/nixos/default.nix` → `modules/machines/nixos/nix-server/configuration.nix`. Pilih layanan server melalui `homelab.services.<nama>.enable` di `modules/machines/nixos/nix-server/homelab.nix`, bukan `configuration.nix` di root. Dashboard Garage berjalan di container eksternal: Caddy tetap meneruskan `s3-admin` ke `127.0.0.1:3909`, bukan ke Admin API Garage.

## Deploy lewat SSH

Dari root repo di mesin dengan `just`, SSH, dan Nix yang bisa build untuk `x86_64-linux`, jalankan:

```bash
just deploy admin@nix-server
```

Ganti `nix-server` setelah `@` dengan alamat atau alias SSH server. Profil flake tetap `nix-server`. Target harus sudah menjalankan NixOS, dan akun SSH perlu izin sudo serta sudah tercantum di `nix.settings.trusted-users` pada sistem yang berjalan. Sudo bisa meminta password dari terminal lokal; tidak perlu membuka shell di server.

Pastikan file Nix baru sudah masuk indeks Git dan profil disk/jaringan cocok dengan target. Resep ini membangun secara lokal, menyalin hasil build, lalu mengaktifkannya. Volume aplikasi dan `/opt/containers/apps/9router/.env` tidak ikut dikirim. Siapkan jalur pemulihan sebelum mengaktifkan perubahan jaringan dari jarak jauh.

## Secret dan migrasi ke repo private

`secrets/secrets.nix` berisi public key penerima. `modules/misc/agenix/default.nix` menentukan file, pemilik dan izin runtime. Saat ini ciphertext dibaca dari `secrets/`. Simpan private key host secara aman di luar Git. Jangan masukkan plaintext ke repo atau Nix store.

1. Siapkan repo **private** kosong. Salin `.gitignore`, `secrets/secrets.nix`, dan ciphertext `secrets/*.age` langsung ke root repo private (tanpa subdirektori `secrets/`). Di `.gitignore` repo private, gunakan `!/*.env.age` untuk ciphertext lingkungan. Periksa daftar file sebelum commit. Pastikan akun yang menjalankan rebuild dapat membaca repo via SSH (deploy key read-only).
2. Untuk memigrasikan Redis tanpa mengganti password klien: dari root repo private, jalankan `agenix -e redis-password.age` pada mesin tepercaya dan masukkan password Redis **yang sudah digunakan**. Tanpa ciphertext ini server tetap memakai `/etc/redis/secrets/password`; pada instalasi baru salah satu dari keduanya wajib tersedia. Jangan hapus file lama sebelum Redis dan klien teruji.
3. Setelah repo private terisi, tambahkan input berikut di blok `inputs` pada `flake.nix` (ganti URL dengan URL sebenarnya):
   ```nix
   secrets = {
     url = "git+ssh://git@HOST/OWNER/nix-private.git";
     flake = false;
   };
   ```
4. Jalankan `nix flake lock`, periksa diff `flake.lock`, lalu `nix flake check` dan `nixos-rebuild build --flake .#nix-server`. Pastikan file modul baru sudah masuk Git. Build tidak membuktikan private key host bisa mendekripsi file.
5. Jangan `switch` saat Tailscale adalah satu-satunya akses tanpa jalur pemulihan. Saat aman untuk aktivasi, periksa sesi SSH Tailscale kedua, status unit, koneksi Redis dan `systemctl --failed`. Pertahankan salinan ciphertext lokal sampai berhasil. Untuk kembali ke sumber lokal, pulihkan `flake.nix` dan `flake.lock` sebelum migrasi serta pakai generasi sistem sebelumnya jika perlu.

Memindahkan ciphertext tidak menghapus riwayat Git dan bukan backup data aplikasi. Konfigurasi ini tidak mengubah firewall, tunnel, disk, atau versi Immich.

## Git untuk admin

`modules/users/admin/age.nix` memakai `~admin/.ssh/id_ed25519`, bukan key host. Untuk mengaktifkan identitas commit khusus repo di `~/Workspace/Projects/`, salin **public key** pasangannya (`id_ed25519.pub`) ke `admin-ed25519.pub` di direktori secret aktif (`secrets/` lokal atau root repo private). Pastikan `secrets.nix` di repo itu sudah memuat aturan `gitIncludes.age`. Jalankan `agenix -e gitIncludes.age` dari direktori secret aktif dan isi bagian `[user]` dengan `name` dan `email`. Commit file `.pub` dan `.age` saja, bukan private key atau plaintext. Jika memakai input private, perbarui pin input `secrets` setelah push.

Tanpa ciphertext, Git tetap aktif tanpa include. Setelah aktivasi, jalankan `git config --show-origin --get user.email` dari dalam repo proyek untuk memastikan identitas berasal dari file include.
