# Keel — Naval Architecture for Household Financial Stability

Keel is a local-first Zig web app that turns a household budget into a small ship-stability model. It helps answer: **how close is this household to capsizing under a shock?**

The app runs entirely on your machine. It serves a single HTML/CSS/JS page plus JSON endpoints from a small Zig stdlib HTTP server; there are no bank integrations, external APIs, or cloud services.

## Features

- Manual entry for income, income reliability, fixed costs, debt payments, emergency fund, liquid assets, variable spending, liabilities, and shock-related reserves.
- Naval-architecture-inspired metrics:
  - displacement: monthly load that must be supported
  - buoyancy: reliable income plus accessible reserves and fast cuts
  - center of gravity: rigidity and debt pressure of obligations
  - metacentric height / GM: stability margin
  - righting moment: ability to recover after shocks
  - free-surface penalty: tempting or irregular money that sloshes and weakens stability
  - load-line warning: maximum safer fixed-obligation level
  - damage stability: job loss, car repair, medical bill, and income squall checks
- SVG hull view showing G, B, M, waterline, heel, ballast needs, and warnings.
- Built-in sample data and a 30-second demo that first capsizes a household budget, then restores stability with ballast and lower fixed obligations.

## Install / Build

Requires Zig 0.14.x.

```bash
cd ~/builds/keel
zig build
```

The binary is installed at:

```bash
./zig-out/bin/keel
```

## Run

```bash
cd ~/builds/keel
zig build run
```

Then open:

```text
http://127.0.0.1:8080
```

You can choose a different port:

```bash
./zig-out/bin/keel 9090
```

## Usage

1. Open the web app.
2. Use **Load sample** or enter household values manually.
3. Click **Analyze stability**.
4. Read the GM classification:
   - `stiff`: strong stability reserve
   - `stable`: positive margin
   - `tender`: upright, but rolls badly under shocks
   - `neutral`: nearly no recovery margin
   - `capsizing`: current load or common shocks overwhelm support
5. Use **30-second capsize → recovery demo** to see the same budget recover after adding ballast, lowering fixed costs, and reducing free-surface slosh.

## JSON API

### Sample data

```bash
curl http://127.0.0.1:8080/api/sample
```

### Analyze

```bash
curl -s http://127.0.0.1:8080/api/analyze \
  -H 'Content-Type: application/json' \
  -d '{
    "monthly_income": 5200,
    "income_reliability": 0.88,
    "fixed_costs": 2450,
    "debt_payments": 650,
    "debt_balance": 16500,
    "emergency_fund": 3200,
    "variable_spending": 1400,
    "variable_volatility": 0.35,
    "flexible_cut_capacity": 550,
    "liquid_assets": 4200,
    "liabilities": 18500,
    "tempting_cash": 900
  }'
```

The response includes `classification`, `gm`, `gm_score`, `righting_moment`, `load_line_fixed_limit`, `ballast_needed`, `warnings`, `recommendations`, `damage`, and `righting_curve`.

## Test

```bash
cd ~/builds/keel
zig build test
```

The Zig tests cover the core financial stability model, including positive GM for robust households, capsizing for overloaded households, free-surface penalties, ballast recommendations, damage stability, and righting-curve samples.

## The naval metaphor

Keel maps household finance to ship stability:

- **Displacement** is the monthly financial load: fixed obligations, debt service, and expected variable spending.
- **Center of gravity (G)** rises when expenses are rigid, debts are heavy, income is volatile, or liabilities dominate assets.
- **Buoyancy (B)** comes from reliable income, emergency reserves, liquid assets, and quickly cuttable expenses.
- **Metacenter (M)** is the household's recovery point after a tilt.
- **GM / metacentric height** is the stability margin. Positive GM creates a righting moment; negative GM indicates likely capsize.
- **Ballast** is deliberately protected emergency cash that lowers financial center of gravity.
- **Free-surface effect** is money that looks available but can slosh away into irregular bills or tempting spending.
- **Load line** marks the safer maximum fixed-obligation level.
- **Damage stability** asks which single flooded compartment — job loss, medical bill, car repair — sinks the household first.

Keel is an educational planning model, not financial, legal, tax, or investment advice.
