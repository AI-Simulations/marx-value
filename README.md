# marx-value

Machine-checked formalisation of Marx's theory of value (*Capital*, Moore-Aveling translation),
in Lean 4 (core library only: no Mathlib, no sorry, no native_decide). Reference text: see
[SOURCES.md](SOURCES.md) — fetched from the Marxists Internet Archive after Anna's Archive and
Mobilism answered 403 to non-browser clients; the Anna's Archive record (e-artnow 2018, all three
volumes) carries the same public-domain Moore-Aveling text.

Amounts are integer labour-minutes; ratios (exchange ratio, rate of surplus-value `s / v`,
general rate of profit `S / K`) are stated cross-multiplied so no division is needed.

## What is proved

| Module | Text | Proved |
|---|---|---|
| `MarxValue/Value` | Vol. I, Ch. 1 | Magnitude of value = socially necessary labour time; exchange at values equates embodied labour, symmetrically and up to a fixed ratio (`x * y' = x' * y`); the same total labour producing more output lowers unit value, and doubling output at the same labour exactly halves it (power-looms); `20 yards of linen = 1 coat` |
| `MarxValue/Surplus` | Vol. I, Ch. 5-12 | Surplus is positive iff the working day exceeds necessary labour; product value `c + v + s = c + T`; excess over capital advanced is exactly surplus labour (valorisation); exchanging equivalents creates nothing, unequal exchange only shifts value; lengthening the day (absolute surplus value) and productivity cheapening wage goods (relative surplus value, with the positivity the rate reading needs) both raise `s / v`; Marx's spinner (Ch. 7): 3s of labour-power embodies 6 hours, and the 12-hour day turns 27s advanced (24s cotton and spindle + 3s labour-power) into 30s of yarn |
| `MarxValue/Transformation` | Vol. III, Ch. 9 | At the general rate of profit (`K * profit = S * k` per sphere): total profit = total surplus value and total price of production = total value; a sector's price equals its value iff its surplus value is exactly the general rate applied to its capital advanced (which, under Marx's equal rate of surplus-value, is composition matching the social average); Marx's five-sector table (values 120/130/140/115/105, prices of production 122 each, deviations cancel to 610 = 610) |

## What "proved" means here

Lean proves the *internal arithmetic consequences* of definitions that encode Marx's
postulates — value as socially necessary labour time, labour-power bought at its value and
consumed for a working day, a uniform profit rate in Chapter 9. It does not prove the empirical
claim that market prices track labour values, and it does not formalise the value-form
derivation (why value must appear as money) or fetishism (Vol. I, Ch. 1 §§3-4, Ch. 3). Read
"Marx's theory is proved" as: these statements follow, without gaps the kernel can find, from
those definitions — where Marx's argument is accounting, the accounting is now checked.

## Run

    python tools/fetch.py     # Capital vols. I & III (EPUB, Moore-Aveling) into sources/ (git-ignored)
    lake build                 # checks every theorem; needs elan

## Check

    python -B -m unittest -q test_marx_value   # from tools/: offline, no Lean needed
    python tools/check.py                       # clean build + axioms of every theorem

## Limits

* Chapter 9 is taken as Marx derives it there: cost prices at values. The simultaneous
  transformation of inputs (Bortkiewicz): whether both aggregate equalities can survive
  repriced inputs is not modelled, and in general they cannot both be imposed — the aggregate
  theorems here are about Marx's first-pass derivation, and the deviation theorem
  (`price_eq_value_iff_surplus_eq_general_rate_profit`) locates exactly where values and production prices
  part company within that derivation.
* Money as measure of value, skilled-labour reduction, rent, interest, turnover and fixed
  capital are abstracted from; Marx's Chapter 9 assumption that constant capital is wholly
  transferred to the annual product is kept.
* No claim is made about any actual economy: no data, no estimation, only the algebra.
