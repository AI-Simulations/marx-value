/-!
# Surplus value: necessary and surplus labour

Karl Marx, *Capital*, Volume One (1867):

* Chapter 4-5: capital circulates as M-C-M′; surplus value cannot arise from circulation,
  where equivalents are exchanged — the buyer who gains by cheating finds the loss offset
  in the next transaction ("Contradictions of the General Formula of Capital").
* Chapter 6, "Buying and Selling of Labour-Power": labour-power is bought at its value, which
  is the labour time necessary to reproduce the worker (the value of his necessary means of
  subsistence); its use-value is peculiar — its consumption creates value.
* Chapter 7, "The Labour Process and the Valorisation Process": on the occasion of its sale
  the value of a day's labour-power is supposed to be three shillings, "and that six hours'
  labour is incorporated in that sum"; the labourer working a longer day than the six hours
  necessary creates surplus value. The value of the product is `c + v + s`: constant capital
  c transferred, variable capital v (the value of labour-power), surplus value s.
* Chapter 9: the rate of surplus-value is `s / v`. Chapter 10 (absolute surplus value:
  lengthening the working day) and Chapter 12 (relative surplus value: rising productivity in
  the wage-goods industries cheapens labour-power and lowers necessary labour at a given
  working day).

Amounts are integer labour-minutes. The rate of exploitation `s / v` is compared
cross-multiplied (`s1 * v2 < s2 * v1`) to avoid division.
-/

namespace MarxValue.Surplus

/-- Surplus labour time: the part of the working day beyond necessary labour (Chapter 7). -/
def surplusLabour (workingDay necessary : Int) : Int := workingDay - necessary

/-- The value of labour-power is the labour time requisite to produce the labourer's necessary
means of subsistence (Chapter 6). -/
def valueOfLabourPower (subsistenceLabour : Int) : Int := subsistenceLabour

/-- The value of the commodity product: `c + v + s` (Chapter 7). -/
def productValue (c v s : Int) : Int := c + v + s

/-- One production process exploits more than another if its rate of surplus-value `s / v` is
larger, compared cross-multiplied (Chapter 9). Read as a comparison of rates this needs
`v1, v2 > 0`; the theorems below state that hypothesis where the rate reading is used. -/
def moreExploiting (v1 s1 v2 s2 : Int) : Prop := s1 * v2 < s2 * v1

/-- Surplus value is positive exactly when the working day exceeds necessary labour
(Chapter 7). -/
theorem surplus_pos_iff (workingDay necessary : Int) :
    0 < surplusLabour workingDay necessary ↔ necessary < workingDay := by
  unfold surplusLabour
  omega

/-- The new value created in the working day is the whole day, however it splits between
necessary and surplus labour: `c + v + s = c + T` when `v` is necessary labour `N` and
`s = T - N` (Chapter 7). Constant capital only transfers its old value; labour adds `T`. -/
theorem product_value_eq_capital_plus_day (c workingDay necessary : Int) :
    productValue c necessary (surplusLabour workingDay necessary) = c + workingDay := by
  show c + necessary + (workingDay - necessary) = c + workingDay
  omega

/-- Valorisation: the product's value exceeds the capital advanced (`c + v`) by exactly the
surplus labour, although labour-power was bought at its value (Chapters 6-7). -/
theorem valorisation_excess_eq_surplus (c v s : Int) :
    productValue c v s - (c + v) = s := by
  show c + v + s - (c + v) = s
  omega

/-- Absolute surplus value (Chapter 10): lengthening the working day at given necessary
labour raises both surplus labour and the rate of exploitation. -/
theorem lengthening_day_raises_exploitation {workingDay workingDay' necessary : Int}
    (hlen : workingDay < workingDay') (hN : 0 < necessary) :
    moreExploiting necessary (surplusLabour workingDay necessary)
      necessary (surplusLabour workingDay' necessary) := by
  show (workingDay - necessary) * necessary < (workingDay' - necessary) * necessary
  exact Int.mul_lt_mul_of_pos_right (by omega : workingDay - necessary < workingDay' - necessary) hN

/-- Relative surplus value (Chapter 12): if rising productivity in the industries producing
the worker's necessaries lowers necessary labour from `N` to `N' < N`, then at the same
working day both surplus labour and the rate of exploitation rise. -/
theorem relative_surplus_value_raises_exploitation {workingDay necessary necessary' : Int}
    (hT : 0 < workingDay) (_hN' : 0 < necessary') (hlt : necessary' < necessary) :
    moreExploiting necessary (surplusLabour workingDay necessary)
        necessary' (surplusLabour workingDay necessary')
      ∧ surplusLabour workingDay necessary < surplusLabour workingDay necessary' := by
  refine ⟨?_, by show workingDay - necessary < workingDay - necessary'; omega⟩
  show (workingDay - necessary) * necessary' < (workingDay - necessary') * necessary
  rw [Int.sub_mul, Int.sub_mul]
  have hm : workingDay * necessary' < workingDay * necessary :=
    Int.mul_lt_mul_of_pos_left hlt hT
  have hc : necessary * necessary' = necessary' * necessary := Int.mul_comm _ _
  omega

/-- Circulation of equivalents creates nothing (Chapter 5): if each party gives value `x` and
receives value `x`, neither holding changes and the total is preserved. Surplus cannot come
from exchange alone. -/
theorem equal_exchange_creates_no_surplus (a b x : Int) :
    a - x + x = a ∧ b - x + x = b ∧ (a - x + x) + (b - x + x) = a + b :=
  ⟨by omega, by omega, by omega⟩

/-- Unequal exchange only shifts value between the parties; the total is still preserved,
the gain of one being the loss of the other (Chapter 5). -/
theorem unequal_exchange_shifts_value (a b x g : Int) :
    (a - x + (x + g)) + (b - (x + g) + x) = a + b
      ∧ a - x + (x + g) = a + g ∧ b - (x + g) + x = b - g :=
  ⟨by omega, by omega, by omega⟩

/-- Marx's spinner arithmetic (Chapter 7): a day's labour-power worth 3 shillings embodies
six hours' labour (360 minutes at 120 minutes per shilling, Marx's rate of 3s to 6 hours).
Worked for the twelve-hour day, the labourer absorbs 12 hours' labour into 20 lbs. of cotton
and spindle worth 24 shillings (2880 minutes of embodied labour, "four days due to the cotton
and the lost steel of the spindle"); the product is 30 shillings (3600 minutes): 27 shillings
`have been transformed into 30 shillings; a surplus-value of 3 shillings has been created`. -/
theorem marx_six_hours_example :
    valueOfLabourPower 360 = 360 ∧ surplusLabour 720 360 = 360
      ∧ productValue 2880 360 360 = 3600 := ⟨rfl, rfl, rfl⟩

end MarxValue.Surplus
