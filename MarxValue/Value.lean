/-!
# Value and socially necessary labour time

Karl Marx, *Capital*, Volume One (1867), Chapter 1 "Commodities": a commodity's value has
abstract human labour as its substance (§1-2) and its magnitude is the labour time socially
necessary for its production (§1):

> "The labour time socially necessary is that required to produce an article under the normal
> conditions of production, and with the average degree of skill and intensity prevalent at the
> time. The introduction of power-looms into England probably reduced by one-half the labour
> required to weave a given quantity of yarn into cloth... the product of one hour of their
> labour represented after the change only half an hour's social labour, and consequently fell
> to one-half its former value."

Exchange value is the phenomenal form of value (§3): in "x commodity A = y commodity B", the
quantities exchanged embody equal quantities of labour, so the exchange ratio is the ratio of
the values per unit. All amounts are integer labour-minutes; ratios are stated cross-multiplied
(`x * vA = y * vB`) so no division is needed.

What is formalised here is the arithmetic Marx asserts in Chapter 1. The derivation of the
value *form* (elementary, expanded, general, money form, §3-4) is dialectical exposition, not
arithmetic, and is not modelled; see README.md "Limits".
-/

namespace MarxValue.Value

/-- The magnitude of a commodity's value: the socially necessary labour time (SNLT) required
to produce one unit of it, in minutes (Chapter 1, §1). -/
def magnitude (snlt : Int) : Int := snlt

theorem magnitude_eq_snlt (snlt : Int) : magnitude snlt = snlt := rfl

/-- `x` units of a commodity with unit value `vA` exchange (at their values) for `y` units of
one with unit value `vB` exactly when the labour embodied in the two quantities is equal:
the value relation of Chapter 1, §3 ("20 yards of linen = 1 coat"). -/
def exchangesEqually (x y vA vB : Int) : Prop := x * vA = y * vB

/-- Exchange at equal values is symmetric, as the equation `x A = y B` can be read either way
(Chapter 1, §3, on the implied opposite relation). -/
theorem exchangesEqually_symm {x y vA vB : Int} (h : exchangesEqually x y vA vB) :
    exchangesEqually y x vB vA := h.symm

/-- If `x` units of A exchange for `y` units of B at their values, and `x'` for `y'`, the two
exchange quantities are proportional: `x * y' = x' * y` — the ratio of quantities exchanged is
fixed by the ratio of unit values. -/
theorem exchange_quantity_unique_up_to_scale {x y x' y' vA vB : Int}
    (hvA : vA ≠ 0) (h : exchangesEqually x y vA vB) (h' : exchangesEqually x' y' vA vB) :
    x * y' = x' * y := by
  have h : x * vA = y * vB := h
  have h' : x' * vA = y' * vB := h'
  have step : (x * y') * vA = (x' * y) * vA := by
    calc (x * y') * vA = (x * vA) * y' := by ac_rfl
      _ = (y * vB) * y' := by rw [h]
      _ = y * (y' * vB) := by ac_rfl
      _ = y * (x' * vA) := by rw [← h']
      _ = (x' * y) * vA := by ac_rfl
  exact Int.eq_of_mul_eq_mul_right hvA step

/-- Chapter 1, §1: value varies inversely with the productiveness of labour. If the same total
society labour `L` produces `q1` units before and `q2 > q1` units after a rise in productivity
(unit labour `u1`, `u2` with `q1 * u1 = L = q2 * u2`), the value per unit falls: `u2 < u1`.
The power-looms case is `q2 = 2 * q1`, giving `u2` half of `u1` by the same equations. -/
theorem unit_value_falls_as_output_rises {L q1 q2 u1 u2 : Int}
    (hq1 : 0 < q1) (hlt : q1 < q2) (hu2 : 0 < u2)
    (h1 : q1 * u1 = L) (h2 : q2 * u2 = L) : u2 < u1 := by
  by_cases h : u2 < u1
  · exact h
  · exfalso
    have hge : u1 ≤ u2 := by omega
    have step1 : q1 * u1 ≤ q1 * u2 :=
      Int.mul_le_mul_of_nonneg_left hge (by omega : 0 ≤ q1)
    have step2 : q1 * u2 < q2 * u2 := Int.mul_lt_mul_of_pos_right hlt hu2
    omega

/-- The power-looms case itself (Chapter 1, §1): if the same total labour `L` first makes
`q1` units and then `2 * q1` units, the labour per unit exactly halves, `u1 = 2 * u2` — "the
product of one hour of their labour represented after the change only half an hour's social
labour, and consequently fell to one-half its former value". -/
theorem power_looms_halve_unit_value {L q1 u1 u2 : Int}
    (hq1 : q1 ≠ 0) (h1 : q1 * u1 = L) (h2 : (2 * q1) * u2 = L) : u1 = 2 * u2 := by
  apply Int.eq_of_mul_eq_mul_left hq1
  calc q1 * u1 = L := h1
    _ = (2 * q1) * u2 := h2.symm
    _ = q1 * (2 * u2) := by ac_rfl

/-- Marx's example form (Chapter 1, §3): "20 yards of linen = 1 coat". In units where a yard
counts 1 and a coat counts 20 (an illustrative normalisation, not labour times Marx states),
the equation is `20 * 1 = 1 * 20`. -/
theorem linen_coat_example : exchangesEqually 20 1 1 20 ∧ magnitude 20 = 20 := ⟨rfl, rfl⟩

end MarxValue.Value
