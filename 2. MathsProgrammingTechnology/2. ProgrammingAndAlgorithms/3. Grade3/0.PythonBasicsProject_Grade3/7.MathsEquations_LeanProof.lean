/-
===============================================================================
  6.MathsEquations_LeanProof.lean
  Generalized Formal Proof in Lean 4 for:
    6. HW-07122026-Maths_Equations.py

  System of two linear equations in two variables:
      a * x + b * y = c
      d * x + e * y = f

  Companion Guide:
    6.MathsEquations_LeanProof_Guide.md

  How to run / verify this file in your terminal:
    lean "6.MathsEquations_LeanProof.lean"

  If Lean exits with NO errors, every single theorem in this file is
  100% mathematically verified for ALL infinitely many rational numbers!
===============================================================================
-/

import Std

/-!
===============================================================================
PART 1: FROM PYTHON TO LEAN — WRITING OUR FUNCTIONS
===============================================================================
In `6. HW-07122026-Maths_Equations.py`, we wrote:

    def equation(a, b, c, d, e, f):
        x = ((c * e) - (f * b)) / ((a * e) - (d * b))
        y = ((a * f) - (c * d)) / ((a * e) - (d * b))
        ...
        return x, y

    def verification(a, b, c, d, e, f, x, y):
        return (a*x + b*y == c) and (d*x + e*y == f)

Below are the EXACT same functions translated into Lean 4!
We use `Rat` (rational numbers / exact fractions like 2, -3/5, 1/3) so there
are NEVER any floating-point rounding errors.
-/

/-- The formula for `x` from `6. HW-07122026-Maths_Equations.py`. -/
def solveX (a b c d e f : Rat) : Rat :=
  ((c * e) - (f * b)) / ((a * e) - (d * b))

/-- The formula for `y` from `6. HW-07122026-Maths_Equations.py`. -/
def solveY (a b c d e f : Rat) : Rat :=
  ((a * f) - (c * d)) / ((a * e) - (d * b))

/-- Returns the pair `(x, y)` just like Python's `equation(a, b, c, d, e, f)`. -/
def equation (a b c d e f : Rat) : Rat × Rat :=
  (solveX a b c d e f, solveY a b c d e f)

/-- Checks whether `(x, y)` satisfies both equations, just like Python's `verification(...)`. -/
def verification (a b c d e f x y : Rat) : Bool :=
  (a * x + b * y == c) && (d * x + e * y == f)

/-!
Let's run the exact 5 homework test cases from `6. HW-07122026-Maths_Equations.py`!
`#eval` tells Lean to compute the answer right away (like Python's `print`).
-/

#eval equation 4 5 23 6 7 33    -- Test 1: expected (2, 3)
#eval equation 4 10 66 3 6 42   -- Test 2: expected (4, 5)
#eval equation 3 7 29 6 4 38    -- Test 3: expected (5, 2)
#eval equation 4 2 30 3 4 40    -- Test 4: expected (4, 7)
#eval equation 3 7 39 4 5 39    -- Test 5: expected (6, 3)

-- We can also PROVE each of the 5 homework test cases as mini-theorems!
theorem hw_test_1 : equation 4 5 23 6 7 33 = (2, 3) := by
  simp [equation, solveX, solveY]; grind

theorem hw_test_2 : equation 4 10 66 3 6 42 = (4, 5) := by
  simp [equation, solveX, solveY]; grind

theorem hw_test_3 : equation 3 7 29 6 4 38 = (5, 2) := by
  simp [equation, solveX, solveY]; grind

theorem hw_test_4 : equation 4 2 30 3 4 40 = (4, 7) := by
  simp [equation, solveX, solveY]; grind

theorem hw_test_5 : equation 3 7 39 4 5 39 = (6, 3) := by
  simp [equation, solveX, solveY]; grind

/-!
BONUS DEMO: Why `6. HW-07122026-Maths_Equations.py` had a commented-out `math.isclose(...)`!
Consider:  3x + 7y = 1  and  4x + 11y = 2.
The exact solution is x = -3/5 = -0.6 and y = 2/5 = 0.4.
In 64-bit Float (used by Python), rounding error makes `3*(-0.6) + 7*(0.4) == 1.0` evaluate to FALSE!
In Lean's exact `Rat`, fractions have ZERO rounding error!
-/
def checkWithFloat (a b c d e f : Float) : Bool :=
  let x := ((c * e) - (f * b)) / ((a * e) - (d * b))
  let y := ((a * f) - (c * d)) / ((a * e) - (d * b))
  (a * x + b * y == c) && (d * x + e * y == f)

#eval checkWithFloat 3 7 1 4 11 2                   -- false! (Float rounding error!)
#eval equation 3 7 1 4 11 2                         -- (-3/5, 2/5) (Exact!)
#eval verification 3 7 1 4 11 2 (-3 / 5) (2 / 5)    -- true! (Exact!)

theorem fraction_exact_test :
    equation 3 7 1 4 11 2 = (-3 / 5, 2 / 5) ∧
    verification 3 7 1 4 11 2 (-3 / 5) (2 / 5) = true := by
  simp [equation, solveX, solveY, verification]
  grind


/-!
===============================================================================
PART 2: WARM-UP PROOF (System 1 from Class Notes)
===============================================================================
Before proving the full 6-variable system, let's warm up on the simplest system
from Page 1 of your class notes:
    x + y = k₁
    x - y = k₂
-/

theorem warmup_system_1 (x y k₁ k₂ : Rat)
    (h₁ : x + y = k₁)
    (h₂ : x - y = k₂) :
    x = (k₁ + k₂) / 2 ∧ y = (k₁ - k₂) / 2 := by
  -- Step 1: Add the two equations to eliminate y -> 2 * x = k₁ + k₂
  have h_add : 2 * x = k₁ + k₂ := by
    calc 2 * x = (x + y) + (x - y) := by grind
         _     = k₁ + k₂           := by rw [h₁, h₂]

  -- Step 2: Subtract the two equations to eliminate x -> 2 * y = k₁ - k₂
  have h_sub : 2 * y = k₁ - k₂ := by
    calc 2 * y = (x + y) - (x - y) := by grind
         _     = k₁ - k₂           := by rw [h₁, h₂]

  -- Step 3: Split the AND (`∧`) goal into two sub-goals: one for x, one for y
  constructor
  · -- Sub-goal 1: divide 2 * x = k₁ + k₂ by 2
    calc x = (2 * x) / 2   := by grind
         _ = (k₁ + k₂) / 2 := by rw [h_add]
  · -- Sub-goal 2: divide 2 * y = k₁ - k₂ by 2
    calc y = (2 * y) / 2   := by grind
         _ = (k₁ - k₂) / 2 := by rw [h_sub]


/-!
===============================================================================
PART 3: THE GENERALIZED PROOFS FOR `6. HW-07122026-Maths_Equations.py`
===============================================================================
Testing 5 cases in Python only tells us those 5 worked.
Now we prove that the formulas work for ALL infinitely many rational numbers
`a, b, c, d, e, f` at once—as long as we do not divide by zero (`a * e - d * b ≠ 0`)!

Notice there are TWO directions to a complete mathematical proof:
  1. SOUNDNESS ("Our formula ALWAYS works!"):
     Plugging `solveX` and `solveY` into `a*x + b*y` and `d*x + e*y` gives `c` and `f`.
  2. UNIQUENESS ("Our formula is the ONLY answer!"):
     If ANY `x` and `y` satisfy both equations, they MUST equal `solveX` and `solveY`.
-/

/--
THEOREM 1 (Soundness — Step-by-Step):
For ANY rational numbers `a, b, c, d, e, f`, as long as `a * e - d * b ≠ 0`,
plugging `solveX` and `solveY` into both equations gives `c` and `f`.
-/
theorem formula_satisfies_equations (a b c d e f : Rat)
    (h_det : (a * e) - (d * b) ≠ 0) :
    a * (solveX a b c d e f) + b * (solveY a b c d e f) = c ∧
    d * (solveX a b c d e f) + e * (solveY a b c d e f) = f := by
  -- Replace `solveX` and `solveY` with their actual formulas
  unfold solveX solveY
  -- Split the `∧` (AND) goal into Equation 1 and Equation 2
  constructor
  · -- Sub-goal 1: Check `a * x + b * y = c`
    calc a * (((c * e) - (f * b)) / ((a * e) - (d * b))) +
         b * (((a * f) - (c * d)) / ((a * e) - (d * b)))
        -- Combine the two fractions over the common denominator `(a * e) - (d * b)`
        = (a * ((c * e) - (f * b)) + b * ((a * f) - (c * d))) / ((a * e) - (d * b)) := by grind
        -- Expand brackets: notice `- a * f * b` and `+ b * a * f` cancel out!
      _ = (a * c * e - a * f * b + b * a * f - b * c * d) / ((a * e) - (d * b))     := by grind
        -- Factor `c` out of the remaining numerator terms `a * c * e - b * c * d`
      _ = (c * ((a * e) - (d * b))) / ((a * e) - (d * b))                           := by grind
        -- Cancel `(a * e) - (d * b)` from top and bottom (safe because `h_det` says ≠ 0!)
      _ = c                                                                          := by grind
  · -- Sub-goal 2: Check `d * x + e * y = f`
    calc d * (((c * e) - (f * b)) / ((a * e) - (d * b))) +
         e * (((a * f) - (c * d)) / ((a * e) - (d * b)))
        -- Combine over the common denominator `(a * e) - (d * b)`
        = (d * ((c * e) - (f * b)) + e * ((a * f) - (c * d))) / ((a * e) - (d * b)) := by grind
        -- Expand brackets: notice `d * c * e` and `- e * c * d` cancel out!
      _ = (d * c * e - d * f * b + e * a * f - e * c * d) / ((a * e) - (d * b))     := by grind
        -- Factor `f` out of the remaining numerator terms `e * a * f - d * f * b`
      _ = (f * ((a * e) - (d * b))) / ((a * e) - (d * b))                           := by grind
        -- Cancel `(a * e) - (d * b)` from top and bottom (safe because `h_det` says ≠ 0!)
      _ = f                                                                          := by grind

/--
THEOREM 2 (Python's `verification` Function ALWAYS Returns `true`!):
In Python, we saw `Verified: True` for 5 test cases.
Here we PROVE that `verification` returns `true` for ALL infinitely many
valid inputs `(a, b, c, d, e, f)` with `(a * e) - (d * b) ≠ 0`!
-/
theorem verification_always_true (a b c d e f : Rat)
    (h_det : (a * e) - (d * b) ≠ 0) :
    let (x, y) := equation a b c d e f
    verification a b c d e f x y = true := by
  -- Use Theorem 1 to get proofs `h1` and `h2` that both equations hold
  have ⟨h1, h2⟩ := formula_satisfies_equations a b c d e f h_det
  -- Unfold `equation` and `verification` and simplify using `h1` and `h2`
  simp [equation, verification, h1, h2]

/--
THEOREM 3 (Uniqueness / Derivation — Just Like Maths Class!):
Suppose ANY numbers `x` and `y` satisfy:
    h₁ : a * x + b * y = c
    h₂ : d * x + e * y = f
and `(a * e) - (d * b) ≠ 0`.
Then `x` MUST equal `solveX a b c d e f`, and `y` MUST equal `solveY a b c d e f`.
-/
theorem solution_is_unique (a b c d e f x y : Rat)
    (h_det : (a * e) - (d * b) ≠ 0)
    (h₁ : a * x + b * y = c)
    (h₂ : d * x + e * y = f) :
    x = solveX a b c d e f ∧ y = solveY a b c d e f := by
  unfold solveX solveY
  -- Step 1: Eliminate `y` by computing (Equation 1) * e - (Equation 2) * b
  have h_elim_y : ((a * e) - (d * b)) * x = (c * e) - (f * b) := by
    calc ((a * e) - (d * b)) * x
        = (a * x + b * y) * e - (d * x + e * y) * b := by grind
      _ = (c * e) - (f * b)                         := by rw [h₁, h₂]

  -- Step 2: Eliminate `x` by computing a * (Equation 2) - (Equation 1) * d
  have h_elim_x : ((a * e) - (d * b)) * y = (a * f) - (c * d) := by
    calc ((a * e) - (d * b)) * y
        = a * (d * x + e * y) - (a * x + b * y) * d := by grind
      _ = (a * f) - (c * d)                         := by rw [h₁, h₂]

  -- Step 3: Divide both sides by `(a * e) - (d * b)` (safe because `h_det` says ≠ 0!)
  constructor
  · -- Sub-goal 1: Prove `x = ((c * e) - (f * b)) / ((a * e) - (d * b))`
    calc x = (((a * e) - (d * b)) * x) / ((a * e) - (d * b)) := by grind
         _ = ((c * e) - (f * b)) / ((a * e) - (d * b))       := by rw [h_elim_y]
  · -- Sub-goal 2: Prove `y = ((a * f) - (c * d)) / ((a * e) - (d * b))`
    calc y = (((a * e) - (d * b)) * y) / ((a * e) - (d * b)) := by grind
         _ = ((a * f) - (c * d)) / ((a * e) - (d * b))       := by rw [h_elim_x]

/--
THEOREM 4 (The Complete "If and Only If" Theorem):
Combines Theorem 1 (Soundness) and Theorem 3 (Uniqueness) into one master theorem!
When `(a * e) - (d * b) ≠ 0`, a pair `(x, y)` solves the system IF AND ONLY IF (`↔`)
it equals our formula `(solveX, solveY)`.
-/
theorem two_variable_equations_iff (a b c d e f x y : Rat)
    (h_det : (a * e) - (d * b) ≠ 0) :
    (a * x + b * y = c ∧ d * x + e * y = f) ↔
    (x = solveX a b c d e f ∧ y = solveY a b c d e f) := by
  constructor
  · -- Forward direction (→): If `(x, y)` solves both equations, it MUST equal our formula
    intro ⟨h₁, h₂⟩
    exact solution_is_unique a b c d e f x y h_det h₁ h₂
  · -- Backward direction (←): If `(x, y)` equals our formula, it solves both equations
    intro ⟨hx, hy⟩
    rw [hx, hy]
    exact formula_satisfies_equations a b c d e f h_det

/--
THEOREM 5 (Lean Automation Showcase):
Once you understand the step-by-step proof above, look how fast Lean 4's built-in
`grind` tactic can prove the exact same master theorem automatically!
-/
theorem two_variable_equations_short (a b c d e f x y : Rat)
    (h_det : (a * e) - (d * b) ≠ 0) :
    (a * x + b * y = c ∧ d * x + e * y = f) ↔
    (x = solveX a b c d e f ∧ y = solveY a b c d e f) := by
  unfold solveX solveY
  grind


/-!
===============================================================================
PART 4: WHY DO WE NEED `(a * e) - (d * b) ≠ 0`? (THE DETECTIVE CASES!)
===============================================================================
When the determinant `(a * e) - (d * b)` equals 0, our formula would divide by 0!
Geometrically, the two lines either:
  - Case A: Are PARALLEL and never meet -> ZERO solutions!
  - Case B: Are the EXACT SAME LINE -> INFINITELY MANY solutions!
Let's PROVE both cases in Lean!
-/

/--
THEOREM 6 (Case A — Parallel Lines, No Solution):
System: `2x + 4y = 6` and `1x + 2y = 5`.
Here `a*e - d*b = 2*2 - 1*4 = 0`.
We prove by contradiction (`6 = 10`!) that NO pair `(x, y)` can ever solve this system.
-/
theorem parallel_lines_no_solution :
    ¬ ∃ x y : Rat, 2 * x + 4 * y = 6 ∧ 1 * x + 2 * y = 5 := by
  -- Assume for contradiction that some `x` and `y` solve both equations
  intro ⟨x, y, h₁, h₂⟩
  -- Multiply Equation 2 by 2 to deduce `6 = 10`!
  have h_impossible : (6 : Rat) = 10 := by
    calc (6 : Rat) = 2 * x + 4 * y       := by rw [h₁]
         _         = 2 * (1 * x + 2 * y) := by grind
         _         = 2 * 5               := by rw [h₂]
         _         = 10                  := by grind
  -- `6 = 10` is impossible, so our assumption must be false!
  grind

/--
THEOREM 7 (Case B — Same Line, Infinitely Many Solutions):
System: `2x + 4y = 6` and `1x + 2y = 3`.
Here `a*e - d*b = 2*2 - 1*4 = 0`.
For EVERY rational number `t` you pick, `(x = 3 - 2*t, y = t)` solves BOTH equations!
For example: `t = 0` gives `(3, 0)`, `t = 1` gives `(1, 1)`, `t = 100` gives `(-197, 100)`, ...
-/
theorem same_line_infinitely_many_solutions (t : Rat) :
    2 * (3 - 2 * t) + 4 * t = 6 ∧ 1 * (3 - 2 * t) + 2 * t = 3 := by
  constructor
  · grind
  · grind


/-!
===============================================================================
PART 5: ZERO-CHEATING CERTIFICATE (`#print axioms`)
===============================================================================
In Lean, you can always audit a theorem with `#print axioms` to be 100% sure
nobody snuck in `sorry` (`sorryAx`) or any fake assumption!
Only standard mathematical axioms (`propext`, `Classical.choice`, `Quot.sound`)
should appear.
-/

#print axioms formula_satisfies_equations
#print axioms verification_always_true
#print axioms solution_is_unique
#print axioms two_variable_equations_iff
#print axioms parallel_lines_no_solution
#print axioms same_line_infinitely_many_solutions
