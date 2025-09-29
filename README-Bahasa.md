
# IAP CLI - Tools Helper untuk Koneksi IAP Google Cloud

Sebuah tools CLI yang simple dan interaktif untuk me-manage koneksi SSH dan Port Forwarding ke Google Cloud VM melalui Identity-Aware Proxy (IAP).

Script ini dirancang untuk developer yang membutuhkan cara yang cepat dan mudah untuk terhubung ke resource GCP tanpa harus membuat command `gcloud` secara manual, terutama ketika bekerja di banyak project.

---
## 🚀 Fitur

-   **Menu Interaktif**: Menu user-friendly untuk memilih aksi Anda (SSH atau Port Forward).
-   **Prerequisite Checks**: Verifikasi otomatis untuk memastikan `gcloud` sudah ter-install dan Anda sudah terotentikasi.
-   **Pemilihan Project & VM Interaktif**: Menampilkan daftar project dan VM secara interaktif agar Anda dapat memilih target.
-   **Smart Auto-Selection**: Jika hanya ada satu project atau VM yang ditemukan, item tersebut akan dipilih secara otomatis untuk mempercepat workflow.
-   **Secure Port Forwarding**: Membuat tunnel aman ke sebuah port di VM Anda dengan mudah (misalnya, untuk akses database) tanpa mengeksposnya ke internet.
-   **Port Lokal Otomatis**: Untuk port forwarding, script akan secara otomatis menemukan local port yang tersedia di mesin Anda.

---
## ✅ Prerequisites

Sebelum memulai, pastikan Anda telah meng-install dan mengkonfigurasi hal berikut:

1.  **Bash**: Script ini dirancang untuk Linux, macOS, atau Windows Subsystem for Linux (WSL).
2.  **Google Cloud SDK**: `gcloud` CLI harus sudah ter-install dan tersedia di `PATH` sistem Anda.
3.  **Python 3**: Dibutuhkan untuk fitur seleksi port lokal otomatis. Umumnya sudah ter-install di sistem operasi modern.
4.  **Izin IAM**: User atau service account yang terotentikasi dengan `gcloud` memerlukan role berikut di project GCP Anda:
    -   `Compute Viewer` (atau role dengan permission `compute.instances.list` dan `compute.projects.get`).
    -   `IAP-secured Tunnel User`.

---
## 💾 Instalasi

1.  **Download Script**
    Clone repositori ini ke mesin lokal Anda.
    ```bash
    git clone [https://github.com/mfakhriabdillah/iap-cli.git](https://github.com/mfakhriabdillah/iap-cli.git)
    cd iap-cli
    ```

2.  **Berikan Izin Eksekusi (Executable)**
    Berikan permission eksekusi pada file script.
    ```bash
    chmod +x iap-cli.sh
    ```

3.  **(Direkomendasikan) Pindahkan ke PATH**
    Agar dapat diakses dari direktori mana pun, pindahkan script ke lokasi di `PATH` sistem Anda dan ganti namanya.
    ```bash
    sudo mv iap-cli.sh /usr/local/bin/iap-cli
    ```

---
## 💡 Penggunaan

Setelah ter-install, cukup jalankan command berikut dari terminal Anda:

```bash
iap-cli
```

Script akan memandu Anda melalui langkah-langkah berikut:
1.  **Pilih Aksi**: Pilih antara "Connect to VM via SSH" atau "Forward Port".
2.  **Pilih Project**: Daftar project yang tersedia akan ditampilkan untuk Anda pilih.
3.  **Pilih VM**: Daftar VM di dalam project yang dipilih akan ditampilkan.
4.  **Hubungkan**:
    -   Jika Anda memilih **SSH**, sesi shell yang aman akan segera dimulai.
    -   Jika Anda memilih **Port Forward**, Anda akan diminta memasukkan port remote di VM (contoh: `3306`). Script kemudian akan memulai tunnel dan menampilkan port lokal yang telah dibuka untuk Anda.

Untuk menghentikan port forwarding tunnel, kembali ke jendela terminal tempat tunnel berjalan dan tekan `Ctrl + C`.

---
## 📜 Lisensi

Project ini dilisensikan di bawah Lisensi MIT - lihat file [LICENSE](https://github.com/mfakhriabdillah/iap-cli/blob/main/LICENSE) untuk detailnya.