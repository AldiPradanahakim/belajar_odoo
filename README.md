# Belajar Odoo

Environment development Odoo 17 berbasis Docker Compose, lengkap dengan PostgreSQL dan direktori `addons` untuk modul kustom.

## Stack

| Komponen | Versi |
|---|---|
| Odoo | 17.0 |
| PostgreSQL | 15 |
| Docker Compose | v2 |

## Struktur Proyek

```
.
├── addons/                 # Modul Odoo kustom (dimount ke /mnt/extra-addons)
│   └── estate/             # Contoh modul "Real Estate"
├── etc/odoo/
│   ├── odoo.conf           # Konfigurasi lokal (tidak di-commit)
│   └── odoo.conf.example   # Template konfigurasi
├── var/lib/                # Data runtime: filestore, sessions, PostgreSQL (tidak di-commit)
├── .env                    # Kredensial lokal (tidak di-commit)
├── .env.example            # Template environment
├── docker-compose.yml
└── Makefile
```

## Prasyarat

- Docker Engine + Docker Compose v2
- `make` (opsional, untuk shortcut perintah)

## Setup

1. Clone repository:

   ```bash
   git clone https://github.com/AldiPradanahakim/belajar_odoo.git
   cd belajar_odoo
   ```

2. Buat file konfigurasi dari template:

   ```bash
   cp .env.example .env
   cp etc/odoo/odoo.conf.example etc/odoo/odoo.conf
   ```

3. Sesuaikan password. **`PASSWORD` di `.env` harus sama dengan `db_password` di `etc/odoo/odoo.conf`**, dan `POSTGRES_PASSWORD` harus sama dengan `PASSWORD` karena PostgreSQL dan Odoo memakai user yang sama.

4. Jalankan stack:

   ```bash
   make start
   ```

5. Buka <http://localhost:8069>, lalu buat database baru (misalnya `odoo_development`) dengan user `odoo`.

## Perintah

| Perintah | Fungsi |
|---|---|
| `make start` | Menjalankan container di background |
| `make stop` | Menghentikan dan menghapus container |
| `make restart` | Restart container |
| `make console` | Odoo shell interaktif |
| `make psql` | Shell PostgreSQL interaktif |
| `make logs odoo` | Log container Odoo |
| `make logs db` | Log container PostgreSQL |
| `make addon <nama_modul>` | Restart stack dan upgrade modul, mis. `make addon estate` |

Default database untuk `make console` dan `make psql` adalah `odoo_development`; override dengan `make console WEB_DB_NAME=nama_db`.

## Menambah Modul

1. Buat folder di `addons/`, misalnya `addons/nama_modul/`.
2. Tambahkan `__init__.py` dan `__manifest__.py`.
3. Restart Odoo, aktifkan developer mode, lalu **Apps > Update Apps List**.

Modul akan otomatis terbaca karena `addons` dimount ke `/mnt/extra-addons` dan terdaftar di `addons_path`.

## Catatan Keamanan

File berikut diabaikan oleh Git dan **jangan pernah di-commit**:

- `.env` — kredensial database dan master password.
- `etc/odoo/odoo.conf` — berisi kredensial database dan hash master password.
- `var/lib/` — data runtime Odoo (filestore, sessions) dan data PostgreSQL; ukurannya besar dan bersifat lokal.

Selalu gunakan template `.env.example` dan `etc/odoo/odoo.conf.example` sebagai acuan.
