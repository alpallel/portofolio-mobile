# MyPortfolio Mobile

[![CI](https://github.com/alpallel/portofolio-mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/alpallel/portofolio-mobile/actions/workflows/main.yaml)

- **Repo Backend:** https://github.com/alpallel/portofolio
- **URL Dasar API:** https://alfarrel-ersya-myportofolio.pws.cs.ui.ac.id/api/v1/

## PANDUAN SETUP LOKAL

- Clone repository dan change directory ke directory proyek:
    ```bash
    git clone https://github.com/alpallel/portofolio-mobile.git
    cd portofolio-mobile
    ```

- Install dependencies:
    ```bash
    flutter pub get
    ```

- Run `json_serializable` (`*.g.dart`):
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```

- Run locally:
    - Emulator Android :
        ```bash
        flutter run
        ```
    - Chrome / Linux Desktop (terhadap server Django lokal):
        ```bash
        flutter run --dart-define=API_BASE_URL=http://localhost:8000
        ```
    - Terhadap backend Django yang sudah di-*deploy* (PWS):
        ```bash
        flutter run --dart-define=API_BASE_URL=https://alfarrel-ersya-myportofolio.pws.cs.ui.ac.id
        ```

## Tugas

### Tugas 7

1. *Widget tree* adalah struktur pohon hierarkis yang terbentuk dari komposisi widget-widget yang saling bersarang untuk membangun antarmuka aplikasi Flutter. Hubungan *parent-child* bekerja dengan prinsip *parent* meneruskan batasan ukuran (*constraints*) ke bawah ke *child*, lalu *child* menentukan ukurannya di dalam batasan tersebut sebelum *parent* mengatur posisinya di layar.

2. Widget yang digunakan dalam proyek ini:
   - MyApp & MaterialApp (`lib/main.dart`): Root widget aplikasi yang mengonfigurasi tema (ThemeData), judul, dan halaman awal.
   - MyHomePage, InfoCard, dan ItemCard (`lib/menu.dart`): Widget kustom (StatelessWidget) untuk halaman menu utama, kartu informasi identitas, dan kartu tombol aksi.
   - Scaffold dan AppBar: Menyediakan kerangka halaman Material beserta judul di bagian atas.
   - SingleChildScrollView, Padding, Center, dan SizedBox: Mengatur scroll vertikal agar tidak overflow, jarak tepi, pemusatan, dan spasi antar elemen.
   - Column, Row, IntrinsicHeight, dan Expanded: Menyusun widget secara vertikal maupun horizontal serta menyamakan tinggi dan membagi lebar ketiga InfoCard secara merata.
   - Card, Container, Material, dan InkWell: Membentuk tampilan kartu, mengatur warna latar tombol, dan menangkap sentuhan pengguna dengan efek ripple.
   - GridView.count, Icon, Text, dan SnackBar: Menampilkan menu dalam 3 kolom berisi ikon dan teks, dan memunculkan message saat tombol ditekan.

3. MaterialApp adalah widget yang menyediakan konfigurasi Material Design seperti tema (ThemeData), navigasi, arah teks, dan dukungan ScaffoldMessenger. Widget ini umumnya digunakan sebagai root widget, agar seluruh halaman dan komponen di bawahnya otomatis mewarisi tema dan konteks yang seragam.

4. StatelessWidget bersifat immutable dan tidak menyimpan state internal yang berubah, sedangkan StatefulWidget memiliki objek State yang bersifat mutable dan dapat membangun ulang UI lewat `setState()`.

   - `StatelessWidget` untuk tampilan statis yang hanya bergantung pada data awal seperti MyHomePage, InfoCard, dan ItemCard. 

   - `StatefulWidget` untuk komponen yang datanya berubah secara interaktif seperti form atau counter.

5. BuildContext adalah referensi lokasi suatu widget di dalam widget tree yang dipakai untuk mengakses ancestor widget di atasnya. Di dalam metode `build(BuildContext context)`, `context` digunakan untuk mengambil konfigurasi atau layanan terdekat.

6. Hot reload mengaplikasikan perubahan kode Dart ke VM yang sedang berjalan tanpa menghilangkan state aplikasi, sedangkan hot restart menjalankan ulang aplikasi dari `main()` sehingga seluruh state direset ke awal. Hot reload saja tidak cukup dan perlu hot restart ketika mengubah `main()`, variabel global/statis, atau `initState()`, sementara full restart dibutuhkan saat mengubah aset di `pubspec.yaml`, menambah plugin native baru, atau mengubah folder native (`android/`/`ios/`).

### Tugas 8

1. Navigator.push() menaruh halaman baru diatas halaman aktif sehingga user bisa kembali lewat tombol back. Navigator.pushReplacement() mengganti halaman aktif di stack dengan halaman baru. Navigator.pop() menutup halaman di paling atas stack untuk kembali ke halaman sebelumnya.

    project_card.dart memakai Navigator.push() agar user dapat kembali ke menu utama dari halaman formulir. Di left_drawer.dart, opsi Halaman Utama memakai Navigator.pushReplacement() untuk mengganti halaman aktif langsung dengan MyHomePage() tanpa push stack navigasi.

2. Scaffold memberikan kerangka tata letak standar yang sama di setiap layar, dengan AppBar sebagai judul konsisten di bagian atas dan LeftDrawer pada properti drawer supaya menu navigasi mudah diakses.

    Warna primer `ColorScheme.fromSeed(seedColor: Colors.indigo)` dari MaterialApp dipakai ulang lewat `Theme.of(context).colorScheme.primary` pada AppBar di menu.dart, project_form.dart, dan experience_form.dart. serta pada DrawerHeader dan tombol Simpan.

3. Tata letak Vertical Column di dalam SingleChildScrollView dipilih agar setiap input form mudah dibaca dan diisi secara berurutan. Saat ruang layar menyempit, Padding menjaga jarak antar-input tetap rapi sementara SingleChildScrollView memungkinkan halaman digulir sehingga tidak terjadi overflow.

4. Saat tombol Simpan ditekan, GlobalKey<FormState> memberi akses ke state Form agar _formKey.currentState!.validate() dapat menjalankan seluruh fungsi validator pada tiap field; jika ada input yg invalid, error message akan muncul dan penyimpanan form dibatalkan. Contoh nilai yang ditolak adalah "example.com" pada field URL, karena tidak diawali http:// atau https://. 
    
    Memilih jenis papan ketik saja belum cukup, karena itu hanya mengatur tampilan tombol keyboard, bukan memaksa aturan data pengguna tetap bisa mengosongkan input, mengetik format salah, atau melakukan paste teks sembarang.

### Tugas 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` memberikan type safety saat compiling, memetakan otomatis field camelCase Dart ke snake_case DRF, serta mencegah field read-only server ikut kekirim saat POST daripada bikin Map<String, dynamic> manual di widget. Pada model Experience,  ini mencegah bug seperti salah ketik key started_at_string/ended_at_string, terkirimnya id/category_display saat POST, maupun 'runtime null error' ketika thumbnail/organization bernilai null dari server.

2. Future harus diinisialisasi di initState() agar permintaan HTTP hanya dikirim sekali saat layar dibuat, bukan berulang tiap kali build() dipanggil oleh perubahan UI. ApiClient melempar ApiException daripada mereturn null pada status non-2xx agar FutureBuilder masuk ke state `snapshot.hasError` (menampilkan pesan error dan tombol Retry) dan pemanggil dapat menangani kode status tertentu seperti 401 (logout dan meminta login ulang).

3. SessionAuthentication bersifat stateful menggunakan cookie session  dan token CSRF, sedangkan TokenAuthentication bersifat stateless dengan mengirim token pada header HTTP `Authorization: Token <key>`. Proyek ini memakai TokenAuthentication karena client mobile tidak bergantung pada cookie/CSRF dan kompatibel lintas platform, sementara SessionAuthentication tetap diaktifkan di web Django agar halaman web dan Django Admin tetap berfungsi.

4. Job `build` menjalankan `build_runner`, pemeriksaan dart format, analisis (`flutter analyze`), pengujian otomatis, dan coveragenya. Sedangkan job `build_apk` berjalan setelah `build` lolos untuk mengcompile APK rilis dan mengunggah `app-release-apk`. Berkas `*.g.dart` dimasukkan ke dalam .gitignore karena hasil generasinya otomatis dibuat ulang oleh `build_runner` di lokal maupun CI, sehingga mencegah merge conflict dan diff berlebihan di git.


## AI Disclosure
Saya memakai Gemini AI untuk membantu saya memahami dan belajar struktur proyek Flutter dan kode Dart, serta bugfixing.

Selain itu AI juga dipakai untuk membantu pembuatan test agar verifikasi fungionalitas tiap komponen lebih mudah
