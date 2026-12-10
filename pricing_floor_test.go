package main

import "testing"

// Kasus nyata dari bot.log 2026-12-03 (MIN_PROFIT_BPS default 12).
func TestFloorPriceStr(t *testing.T) {
	cases := []struct{ buy, want string }{
		{"40.5", "40.6"},          // LTC 15:23 WIB: dulu "40.5" (floor hilang total)
		{"40.33", "40.38"},        // LTC 14:57 WIB: perilaku lama sudah benar
		{"0.000002065", "0.000002068"}, // BONK: dulu "0.000002067" (+9,7 bps, bukan 12)
		{"61.604", "61.678"},      // HYPE: sudah benar
		{"3651.23", "3655.62"},    // XAUT
		{"56240.04", "56307.53"},  // BTC (56240.04*1.0012 = 56307.528048)
	}
	for _, c := range cases {
		if got := floorPriceStr(c.buy); got != c.want {
			t.Errorf("floorPriceStr(%q) = %q, want %q", c.buy, got, c.want)
		}
	}
}
