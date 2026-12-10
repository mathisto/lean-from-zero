import Analysis.Misc.SI
unseal Rat.add Rat.mul Rat.sub Rat.inv
open SI

-- Base-unit exponents are (length, mass, time, current, temperature, amount, intensity).
-- 1. henry = kg m^2 s^-2 A^-2, so the current exponent must be -2; `inductance_unit` gives -3.
example : (inductance_unit : SI_dimensions).units_current ≠ -2 := by decide
-- (what the definition should be: energy / current^2)
example : (energy_unit - (2 • current_unit) : SI_dimensions) = ⟨2, 1, -2, -2, 0, 0, 0⟩ := by decide
-- 2. tesla = Wb / m^2 = kg s^-2 A^-1, so the length exponent must be 0; `magnetic_flux_density_unit` gives 1.
example : (magnetic_flux_density_unit : SI_dimensions).units_length ≠ 0 := by decide
-- 3. Boltzmann constant is J/K: temperature exponent -1; `energy_unit + temperature_unit` gives +1.
example : (energy_unit + temperature_unit : SI_dimensions).units_temperature ≠ -1 := by decide
-- 4. Avogadro constant is 1/mol: amount exponent -1; `N_A : Amount` has +1.
example : (amount_unit : SI_dimensions).units_amount ≠ -1 := by decide
-- 5. vacuum permittivity is F/m (length exponent -3); `ε₀ : Capacitance` has -2.
example : (capacitance_unit : SI_dimensions).units_length ≠ -3 := by decide
-- 6. vacuum permeability is H/m (length exponent 1); `μ₀ : Inductance` has 2.
example : (inductance_unit : SI_dimensions).units_length ≠ 1 := by decide
-- sanity: neighbouring definitions that are right
example : (force_unit : SI_dimensions).units_length = 1 := by decide
example : (magnetic_flux_unit : SI_dimensions).units_length = 2 := by decide
example : (capacitance_unit : SI_dimensions).units_length = -2 := by decide
example : (resistance_unit : SI_dimensions).units_current = -2 := by decide
