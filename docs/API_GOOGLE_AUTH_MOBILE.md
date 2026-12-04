# API Login Google / Gmail — Spesifikasi Backend Laravel

Base URL: `https://flovig.com/api`

## Endpoint yang Dipanggil Aplikasi Mobile

```http
POST /api/auth/google
Content-Type: application/json
Accept: application/json

{
  "id_token": "<google_id_token>",
  "access_token": "<optional>",
  "email": "user@gmail.com",
  "name": "Nama User"
}
```

### Validasi di Backend Laravel
1. Verifikasi `id_token` ke Google:
   `GET https://oauth2.googleapis.com/tokeninfo?id_token=<id_token>`
2. Pastikan:
   - `aud === "836486190227-5dj8qu8pai00eddbi25tmicmnak6mtdr.apps.googleusercontent.com"` (Web Client ID Firebase `flovig-583ec`)
   - `email_verified === "true"`
3. Cari user di tabel `users` berdasarkan `email` dari hasil verifikasi Google (bukan dari body mentah).
4. Jika user tidak ditemukan / tidak aktif → balas `403` `{ "message": "Akun Google belum terdaftar di Flovig." }`.
5. Jika ditemukan & aktif → buat Sanctum token dan balas `200` dengan format identik `/api/auth/login`:

```json
{
  "user": { "...": "..." },
  "token": "1|abc..."
}
```
