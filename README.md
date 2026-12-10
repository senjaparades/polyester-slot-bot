# Poly — Polyester Slot Trading Bot

Slot trading bot for [Polyester](https://polyester.org) (testnet), written in Go.
It rotates capital through 5 slots as fast as possible to maximise spot volume:
each slot buys a screened candidate, then sells it via an OCO order
(TakeProfit + StopLoss managed by the exchange) or a staged limit sell with a
manual stop-loss fallback.

> Testnet only. Real funds are at stake on any live exchange — read the code
> before running it, and never share your API keys.

## How it works

- **Scanner**: candidates from top trend (24h volume), top gainers and top
  losers. Stablecoins are excluded.
- **Screening** (fail-closed): spread, order-book imbalance, 5-minute momentum
  and dislocation/dip-buy gates. A candidate that fails any gate is rejected.
- **Slots**: 5 slots (2 dislocation, 1 dip-buy, 2 normal). Position size is
  computed from total equity (cash + open positions), so capital stays
  deployed instead of idling in cash.
- **Sell**: with `OCO=1`, one TakeProfit limit order and one StopLoss market
  order are placed from the same balance — one fills, the other cancels
  automatically. With `OCO=0` (default), the bot uses a staged limit sell
  (12 bps floor, 8 bps break-even stage) with a 50 bps stop-loss and a
  20-minute market-sell deadline.
- **Fill confirmation**: buy fills are confirmed from the websocket stream
  first (`filled` events); REST `GetOrder` polling is only a fallback, so
  fills are still recognised during API timeout storms.
- **Screening gates**: besides spread, imbalance, momentum and
  dislocation/dip-buy gates, every candidate must also pass a net-edge gate
  (sell floor minus maker fees ≥ 2 bps) and a depth gate (top-3 ask notional
  ≥ one slot size).
- **Safety**: orphan positions (leftover from a restart) are re-listed
  automatically; stale sells are swept; a watchdog systemd timer restores the
  service if the VM is replaced.

## Quick start

```sh
# 1. Copy the secrets template and fill in your own Polyester API key.
cp secrets.ps1.example secrets.ps1
#    POLYESTER_ACCOUNT_ID, POLYESTER_API_KEY_ID, POLYESTER_API_PRIVATE_KEY

# 2. Build.
go build -o polyester-slot-bot .

# 3. Dry-run first (no live orders).
BOT_LIVE=0 ./run-bot-dry.sh

# 4. Go live (testnet).
./run-bot.sh
```

Key environment variables (see `run-bot.sh` for the full list):

| Variable | Default | Meaning |
|---|---|---|
| `BOT_LIVE` | `0` | `1` = place real orders |
| `OCO` | `0` | `1` = sell via OCO, `0` = staged limit sell |
| `MIN_NET_EDGE_BPS` | `2` | Minimum net edge (sell floor minus 2× maker fee) |
| `MIN_TOP_DEPTH_FACTOR` | `1.0` | Top-3 ask notional must cover this × one slot size |
| `MAKER_FEE_BPS` / `TAKER_FEE_BPS` | `3` / `8` | VIP 5 fees, used by the net-edge gate |
| `FUNDS_FACTOR` | `0.95` | Fraction of equity deployed |
| `SELL_PROFIT_MIN` | `5` | Minutes before the sell floor drops to break-even |
| `SELL_STOPLOSS_BPS` | `50` | Stop-loss distance below the buy price |
| `SELL_TIMEOUT_MIN` | `20` | Market-sell the remainder after this many minutes |

## Layout

- `main.go` — main loop, slot assignment, equity-based sizing
- `screening.go` — candidate screening gates
- `orders.go` — buys, OCO sells, staged sells, stop-loss
- `orphans.go` — orphan detection and re-listing
- `slots.go` — slot state, cooldowns, position sizing
- `balance.go` — balances and total-equity calculation
- `cmd/` — read-only helpers (`rawbal`, `listopen`, `listtriggers`,
  `orderhistory`, `vipcheck`, `pxcheck`) and maintenance tools
- `polyester-sdk-go-patched/` — patched fork of the Polyester Go SDK
  (Apache 2.0, see its `LICENSE`/`NOTICE`). The patch adds standalone OCO
  support (`Triggers.CreateOco`) used by `orders.go`.

## Daily stats

`stats/` holds a daily summary of the bot's activity (trades, equity, OCO
results), committed automatically once a day so the project's activity stays
visible.

## Disclaimer

This is a personal trading experiment, not financial advice. The authors are
not responsible for any losses.
