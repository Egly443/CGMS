/-
Copyright (c) 2026 Brian Sanders. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Brian Sanders
-/
module

import CGMS

/-!
# Tests: axioms of the public theorems

Each public theorem must depend only on Lean's three standard axioms. `#guard_msgs` fails the
build if the output of `#print axioms` changes, for example if a `sorry` (`sorryAx`), a custom
`axiom`, or `Lean.ofReduceBool` (from `native_decide`) ever enters the proof.
-/

/--
info: 'SimpleGraph.ramseyNumber_le_four_sub_pow' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_le_four_sub_pow

/--
info: 'SimpleGraph.exists_isNClique_of_four_sub_pow_le' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.exists_isNClique_of_four_sub_pow_le

/--
info: 'SimpleGraph.limsup_ramseyNumber_root_le' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.limsup_ramseyNumber_root_le

/--
info: 'SimpleGraph.ramseyNumber_le_exp_mul_choose' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_le_exp_mul_choose

/--
info: 'SimpleGraph.ramseyNumber_le_four_sub_pow_sharp' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_le_four_sub_pow_sharp

/--
info: 'SimpleGraph.limsup_ramseyNumber_root_le_sharp' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.limsup_ramseyNumber_root_le_sharp

/--
info: 'SimpleGraph.ramseyNumber_le_exp_mul_choose_of_le_tenth' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_le_exp_mul_choose_of_le_tenth

/--
info: 'SimpleGraph.ramseyNumber_le_exp_mul_choose_of_le_fifth' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_le_exp_mul_choose_of_le_fifth

/--
info: 'SimpleGraph.ramseyNumber_le_iff_forall_graph' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_le_iff_forall_graph

/--
info: 'SimpleGraph.ramseyNumber_eq_sInf_graph' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_eq_sInf_graph

/--
info: 'SimpleGraph.two_rpow_half_lt_ramseyNumber' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.two_rpow_half_lt_ramseyNumber

/--
info: 'SimpleGraph.two_rpow_half_lt_ramseyNumber_of_le' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.two_rpow_half_lt_ramseyNumber_of_le

/--
info: 'SimpleGraph.exp_lt_ramseyNumber' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.exp_lt_ramseyNumber

/--
info: 'SimpleGraph.ramseyNumber_le_four_sub_pow_paulson' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms SimpleGraph.ramseyNumber_le_four_sub_pow_paulson
