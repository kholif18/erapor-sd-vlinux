#!/bin/bash

# e-Rapor SD 2025.1 - Linux Bundle Runner (Docker)
# Jalankan: docker compose up -d --build
# Akses:   http://localhost:8535

echo "========================================="
echo "    e-Rapor SD 2025.1 - Docker Runner    "
echo "========================================="
echo ""

cd "$(dirname "$0")"

if ! command -v docker &> /dev/null; then
    echo "Error: docker is not installed. Please install it first."
    exit 1
fi

if ! docker compose version &> /dev/null; then
    echo "Error: 'docker compose' (V2) is not available. Please install it first."
    exit 1
fi

echo "[1/3] Building and starting containers..."
docker compose up -d --build

echo "[2/3] Fixing permissions for upload/cache/pdf folders..."
# Apache in the container runs as www-data; host-created folders must be writable
find writable public -type d -exec chmod 777 {} + 2>/dev/null || true
chmod -R 777 writable public/images public/pdf public/excel public/upgrade public/uploads public/bcfile public/restore public/restoresp public/tempup public/temp 2>/dev/null || true

echo ""
echo "[3/3] Success!"
echo "-----------------------------------------"
echo "Aplikasi sedang diinisialisasi di latar belakang."
echo "PENTING: Proses impor database pertama kali (7.3 MB) membutuhkan waktu sekitar 10-30 detik."
echo ""
echo "Akses e-Rapor melalui peramban web di:"
echo "👉 http://localhost:8535"
echo ""
echo "Untuk melihat log aktivitas kontainer:"
echo "   docker compose logs -f"
echo ""
echo "Untuk mematikan aplikasi:"
echo "   docker compose down"
echo "========================================="
