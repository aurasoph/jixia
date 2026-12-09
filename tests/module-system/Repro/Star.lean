module

/-! A notation another module imports privately, like `Mathlib.Tactic.TypeStar`'s `Sort*`. -/

public section
namespace Repro
syntax "Sort⋆" : term
macro_rules | `(Sort⋆) => `(Sort _)
end Repro
end
