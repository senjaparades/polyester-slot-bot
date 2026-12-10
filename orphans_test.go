package main

import (
	"testing"
	"time"
)

// placementTimeOrphan harus membaca umur dari kedua format ClientOrderID:
// slot-sell-<unixnano>-<seq> dan slm-<unixnano> (jual pasar stop-loss).
// Regresi: slm- dulu mengembalikan false sehingga sweep tidak pernah
// membersihkan sell pasar stop-loss yang nyangkut (XRP 2026-12-05).
func TestPlacementTimeOrphan(t *testing.T) {
	now := time.Now()
	ns := now.UnixNano()

	cases := []struct {
		cid string
		ok  bool
	}{
		{"slot-sell-1796425278548944178-47", true},
		{"slm-1796424483037998797", true},
		{"slm-abc", false},
		{"", false},
		{"slot-sell-abc-47", false},
	}
	for _, tc := range cases {
		_, ok := placementTimeOrphan(tc.cid)
		if ok != tc.ok {
			t.Fatalf("placementTimeOrphan(%q) ok=%v, mau %v", tc.cid, ok, tc.ok)
		}
	}
	// Umur slm- harus terbaca dengan benar (bukan nol).
	pt, _ := placementTimeOrphan("slm-1796424483037998797")
	want := time.Unix(0, 1796424483037998797)
	if !pt.Equal(want) {
		t.Fatalf("placementTimeOrphan slm-: dapat %v, mau %v", pt, want)
	}
	_ = ns
}
