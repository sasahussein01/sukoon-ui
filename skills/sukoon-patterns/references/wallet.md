# Pattern: matte wallet

**Anatomy.** Greeting/avatar -> huge balance + fiat pill -> 4 petal
action tiles (استلام/إرسال/دفع/تبديل) -> ONE vivid sage alert band
peeking between rounded sheets with a white shield button (the
single primary) -> activity ledger. Pay sheet floats over real
blur: real merchant logo, big amount, real QR + barcode, one
confirm, quiet cancel.

**Hierarchy recipe.** Balance is the hero; the alert band is the
only saturated surface; tiles are tint/surface, never four colors.

**Numbers.** Sheet radius 28 petal; band overlap ~14px peek;
section gap 32; action tiles equal width, icon 24, label 12.5.

**Do:** locked shell, data-only params (`SukoonWalletShell`);
real QR (`SukoonQrCode.encode`); honest balances.
**Don't:** gradient balance card, crypto-neon, fake APY, second
banner competing with the alert band.

**Components:** `SukoonWalletShell`, `showSukoonWalletPaySheet`,
`SukoonCompositionGuard` in debug.
