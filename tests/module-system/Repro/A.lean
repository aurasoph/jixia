module

import Repro.Star

/-! Mirrors `Mathlib/Basic/ExistsUnique.lean` and the `@[csimp]` lemmas of
`Mathlib/NumberTheory/LegendreSymbol/JacobiSymbol.lean` (mathlib 348837d, Lean v4.37.0-rc1). -/

@[expose] public section

variable {α : Sort⋆}

def OnlyOne (p : α → Prop) := ∃ x, p x ∧ ∀ y, p y → y = x

namespace Repro.Notation
open Lean

macro "∃!!" x:ident ", " b:term : term => `(OnlyOne fun $x => $b)

syntax "∃!! " ident " ∈' " term ", " term : term

macro_rules
  | `(∃!! $x:ident ∈' $s, $b) => `(∃!! $x, $x = $s ∧ $b)

end Repro.Notation

theorem OnlyOne.intro {p : α → Prop} (w : α) (h₁ : p w) (h₂ : ∀ y, p y → y = w) :
    ∃!! x, p x := ⟨w, h₁, h₂⟩

-- Mirrors JacobiSymbol: `fastLegendreSym` must be usable publicly.
set_option backward.privateInPublic true

def slowId (n : Nat) : Nat := n

private def fastId (n : Nat) : Nat := n

set_option backward.privateInPublic.warn false in
@[csimp] private theorem fastId.eq : @slowId = @fastId := by
  funext n; rfl

end
