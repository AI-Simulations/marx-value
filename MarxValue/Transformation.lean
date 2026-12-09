/-!
# Prices of production: the general rate of profit

Karl Marx, *Capital*, Volume Three (1894), Chapter 9, "Formation of a General Rate of Profit
(Average Rate of Profit) and Transformation of the Values of Commodities into Prices of
Production": competition equalises the rate of profit across spheres of production with
different organic compositions of capital. The general rate is total surplus value over total
capital advanced, and the price of production of a commodity is its cost price (constant +
variable capital) plus average profit on the capital advanced. Marx's table (each capital 100,
rate of surplus-value 100% throughout):

    I. 80c + 20v, s = 20, value 120      IV. 85c + 15v, s = 15, value 115
    II. 70c + 30v, s = 30, value 130     V. 95c + 5v, s = 5, value 105
    III. 60c + 40v, s = 40, value 140

Total capital 500, total surplus value 110, general rate 22%, so each price of production is
122: individual prices deviate from values, the deviations cancel in aggregate.

Amounts are integer labour-minutes (Marx's pounds). The uniform rate is stated
cross-multiplied: `K * profit = S * k` says `profit / k = S / K` without division.

Scope (see README.md "Limits"): this is Marx's Chapter 9 derivation, which takes the cost
price at values. The simultaneous transformation of the inputs (Bortkiewicz's problem) is not
modelled here.
-/

namespace MarxValue.Transformation

/-- The value of a sector's product: `c + v + s`. -/
def sectorValue (c v s : Int) : Int := c + v + s

/-- The price of production: cost price plus the profit on the capital advanced (Chapter 9). -/
def priceOfProduction (c v profit : Int) : Int := c + v + profit

/-- A profit taken at the general rate: `profit / k = S / K`, cross-multiplied, `K` being total
capital advanced and `S` total surplus value. -/
def uniformRate (totalCapital totalSurplus k profit : Int) : Prop :=
  totalCapital * profit = totalSurplus * k

/-- If both spheres take profit at the general rate, total profit equals total surplus value:
aggregate equality II of Chapter 9. -/
theorem total_profit_eq_total_surplus {totalCapital totalSurplus k1 k2 p1 p2 : Int}
    (hK : totalCapital ≠ 0) (hk : k1 + k2 = totalCapital)
    (h1 : uniformRate totalCapital totalSurplus k1 p1)
    (h2 : uniformRate totalCapital totalSurplus k2 p2) :
    p1 + p2 = totalSurplus := by
  have h1 : totalCapital * p1 = totalSurplus * k1 := h1
  have h2 : totalCapital * p2 = totalSurplus * k2 := h2
  have hsum : totalCapital * (p1 + p2) = totalCapital * totalSurplus := by
    calc totalCapital * (p1 + p2) = totalCapital * p1 + totalCapital * p2 := Int.mul_add _ _ _
      _ = totalSurplus * k1 + totalSurplus * k2 := by rw [h1, h2]
      _ = totalSurplus * (k1 + k2) := (Int.mul_add _ _ _).symm
      _ = totalSurplus * totalCapital := by rw [hk]
      _ = totalCapital * totalSurplus := Int.mul_comm _ _
  exact Int.eq_of_mul_eq_mul_left hK hsum

/-- If both spheres take profit at the general rate, total price of production equals total
value: aggregate equality I of Chapter 9. -/
theorem total_price_eq_total_value {c1 v1 s1 c2 v2 s2 p1 p2 totalCapital totalSurplus : Int}
    (hK : totalCapital ≠ 0) (hk : (c1 + v1) + (c2 + v2) = totalCapital)
    (hs : s1 + s2 = totalSurplus)
    (h1 : uniformRate totalCapital totalSurplus (c1 + v1) p1)
    (h2 : uniformRate totalCapital totalSurplus (c2 + v2) p2) :
    priceOfProduction c1 v1 p1 + priceOfProduction c2 v2 p2
      = sectorValue c1 v1 s1 + sectorValue c2 v2 s2 := by
  have hprofit := total_profit_eq_total_surplus hK hk h1 h2
  show (c1 + v1 + p1) + (c2 + v2 + p2) = (c1 + v1 + s1) + (c2 + v2 + s2)
  omega

/-- A sector's price of production equals its value exactly when its own surplus value is
exactly the general rate applied to its capital advanced, `K * s = S * (c + v)`; otherwise
price and value diverge (Chapter 9). Under Marx's table assumption that every sector's rate
of surplus-value is the same (surplus proportional to variable capital), this condition is
also the sector's organic composition matching the social average — but that stronger reading
needs the equal-rate assumption, which this theorem does not make. -/
theorem price_eq_value_iff_surplus_eq_general_rate_profit {c v s p totalCapital totalSurplus : Int}
    (hK : totalCapital ≠ 0) (hu : uniformRate totalCapital totalSurplus (c + v) p) :
    priceOfProduction c v p = sectorValue c v s
      ↔ totalCapital * s = totalSurplus * (c + v) := by
  have hu : totalCapital * p = totalSurplus * (c + v) := hu
  constructor
  · intro h
    have hps : p = s := by
      have h' : c + v + p = c + v + s := h
      omega
    rw [← hps]
    exact hu
  · intro hc
    have hps : p = s := Int.eq_of_mul_eq_mul_left hK (by rw [hu, hc])
    show c + v + p = c + v + s
    omega

/-- Marx's two aggregate equalities for two spheres taking profit at the general rate:
total price of production = total value, and total profit = total surplus value. -/
theorem aggregate_equalities {c1 v1 s1 c2 v2 s2 p1 p2 totalCapital totalSurplus : Int}
    (hK : totalCapital ≠ 0) (hk : (c1 + v1) + (c2 + v2) = totalCapital)
    (hs : s1 + s2 = totalSurplus)
    (h1 : uniformRate totalCapital totalSurplus (c1 + v1) p1)
    (h2 : uniformRate totalCapital totalSurplus (c2 + v2) p2) :
    priceOfProduction c1 v1 p1 + priceOfProduction c2 v2 p2
        = sectorValue c1 v1 s1 + sectorValue c2 v2 s2
      ∧ p1 + p2 = totalSurplus :=
  ⟨total_price_eq_total_value hK hk hs h1 h2,
   total_profit_eq_total_surplus hK hk h1 h2⟩

/-- Marx's Chapter 9 table (five capitals of 100, surplus-value rate 100%): the general rate
is 110 / 500 = 22%, each price of production is 122, while the values are 120, 130, 140, 115,
105 — individual prices deviate from values (sector I shown), the deviations cancel in the
total (610 = 610). -/
theorem marx_example_sector_deviations_cancel :
    priceOfProduction 80 20 22 = 122 ∧ sectorValue 80 20 20 = 120
      ∧ priceOfProduction 70 30 22 = 122 ∧ sectorValue 70 30 30 = 130
      ∧ priceOfProduction 60 40 22 = 122 ∧ sectorValue 60 40 40 = 140
      ∧ priceOfProduction 85 15 22 = 122 ∧ sectorValue 85 15 15 = 115
      ∧ priceOfProduction 95 5 22 = 122 ∧ sectorValue 95 5 5 = 105
      ∧ (122 + 122 + 122 + 122 + 122 : Int) = 120 + 130 + 140 + 115 + 105
      ∧ uniformRate 500 110 100 22
      ∧ priceOfProduction 80 20 22 ≠ sectorValue 80 20 20 :=
  ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl,
   fun h => by have h' : (122 : Int) = 120 := h; omega⟩

end MarxValue.Transformation
