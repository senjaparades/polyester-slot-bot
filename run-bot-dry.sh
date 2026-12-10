#!/bin/bash
# Launcher polyester-slot-bot (Linux).
# Membaca secret dari secrets.ps1 (izin 600, hanya pemiliknya) TANPA pernah
# menampilkan nilainya, lalu menjalankan binary Linux.
# Setting lain mengikuti run.ps1 (default), kecuali MAX_CYCLES=0 (tanpa batas)
# agar bot jalan terus di server.
set -u
DIR="$(cd "$(dirname "$0")" && pwd)"

# Proxy egress VM (dibaca dari file 600 perms; nilai tidak pernah di-log).
# Manual run di shell sudah punya env ini; systemd tidak, jadi dimuat di sini.
if [[ -f "$DIR/proxy.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$DIR/proxy.env"
  set +a
fi

# Parse baris PowerShell: $env:NAMA = "nilai"  ->  export NAMA="nilai"
# Nilai tidak pernah di-echo / di-log.
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ "$line" =~ ^\$env:([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*=[[:space:]]*[\"\'](.*)[\"\'][[:space:]]*$ ]]; then
    export "${BASH_REMATCH[1]}"="${BASH_REMATCH[2]}"
  fi
done < "$DIR/secrets.ps1"

export QUOTE_ASSET="USDT"
export MIN_ORDER="10"
export LIVE_TOP_TREND="10"
export LIVE_TOP_GAIN="10"
export LIVE_TOP_LOSE="5"
export LIVE_MAX_PUMP_BPS="800"
export OVERVIEW_CACHE="60s"
export BUY_OFFSET_BPS="0.5"
export SELL_OFFSET_BPS="1.0"
export BOT_LIVE="0"
export MAX_CYCLES="0"
export PAIRS=""
export ICEBERG="0"
# Optimasi v2 (2026-12-03): screening arah + profit minimum per siklus.
# Dikalibrasi dari dry-run 14:42 WIB: spread riil 0.1-2.5 bps dan imbalance
# riil 0.4-0.5, jadi ambang dipasang longgar supaya bot tetap trading;
# perlindungan utama adalah momentum + floor profit minimum.
# MIN_PROFIT_BPS=12: fee maker VIP4 0.04% x 2 fill = 8 bps/siklus,
# jadi floor harus > 8 bps supaya siklus untung bersih (12 = 8 fee + 4 laba).
export MIN_PROFIT_BPS="12"
# DIP-BUY (2026-12-03): pair jatuh tajam + pasar luas jatuh (BTC+ETH) = oversold,
# justru waktu baik masuk beli cari pantulan. Momentum pair <= -30 bps dan
# BTC+ETH <= -20 bps; imbalance dilonggarkan ke 0.3 saat dip-buy.
export DIP_MOMENTUM_BPS="-30"
export DIP_MARKET_BPS="-20"
export DIP_MIN_IMBALANCE="0.3"
# REKOMENDASI 6-in-1 (2026-12-03 16:09 WIB, DWI: terapkan semua):
# - DIP_BOUNCE_MIN_BPS: dip-buy hanya kalau momentum 1 menit sudah datar/naik
#   (>= -2 bps) = konfirmasi pantulan, jangan beli saat masih terjun bebas.
# - MAX_DIP_SLOTS=1: maksimal 1 slot memegang posisi dip-buy bersamaan.
# - SELL_TIMEOUT_MIN=30: posisi tidak terjual di floor dalam 30 menit ->
#   lepas di harga pasar supaya modal bebas (siklus selesai = volume naik).
# - CLEANUP_ORPHAN_BUYS=1: batalkan order buy yatim saat startup.
export DIP_BOUNCE_MIN_BPS="-2"
export MAX_DIP_SLOTS="1"
export SELL_TIMEOUT_MIN="30"
export CLEANUP_ORPHAN_BUYS="1"
export MIN_SPREAD_BPS="0.5"
export MIN_IMBALANCE="0.5"
export MOMENTUM_MIN_BPS="0"
export SCREEN_TOP_LEVELS="10"

exec "$DIR/polyester-slot-bot-linux"
