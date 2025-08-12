# The Fruit Problem: The Elliptic Curve Solution Guide

![Elliptic Curve Visualization](fruit4.png)

The **Fruit Problem** (also known as the Sum of Egyptian Fractions problem) asks to find positive integers a, b, and c such that **a/(b+c) + b/(a+c) + c/(a+b) = N** where N is a given positive integer. For example, when N = 4, one solution involves numbers with over 80 digits each. This problem is notoriously difficult because solutions involve extremely large numbers, not all values of N have solutions, and the problem reduces to finding rational points on an elliptic curve.

For example, when N = 4, one solution is 
- `a = 154476802108746166441951315019919837485664325669565431700026634898253202035277999`

- `b = 36875131794129999827197811565225474825492979968971970996283137471637224634055579`
- `c = 4373612677928697257861252602371390152816537558161613618621437993378423467772036`

The solution approach transforms the equation into a homogeneous cubic polynomial: `a(a+c)(a+b) + b(b+c)(a+b) + c(b+c)(a+c) - N(a+b)(a+c)(b+c) = 0`. This cubic equation defines an algebraic curve that can be birationally transformed into an elliptic curve in Weierstrass form: `y² = x³ + ax² + bx + c`. 

The algorithm then analyzes the elliptic curve by calculating its rank (which determines if infinite rational solutions exist - rank 0 means no solutions, rank 1 means infinitely many solutions from one generator, rank > 1 means multiple independent generators), finding generator points that produce all rational points on the curve, and identifying the "egg" region (the bounded component where valid solutions must lie).

To find positive solutions, the algorithm starts with a generator point G, computes multiples mG and checks if they map back to positive integers, adds torsion points to adjust the solution if needed, and continues until finding a, b, c > 0. The rational solution is then scaled by the GCD of denominators to obtain the minimal integer solution.

To install SageMath with Homebrew, run `brew update` followed by `brew install --cask sage`. Verify the installation with `sage --version`. If Homebrew installation fails, you can alternatively use conda: `conda config --add channels conda-forge`, then `conda create -n sage sage python=3.9`, and `conda activate sage`.

To run the script, save it as `elliptic_curve.sage` and execute it with `sage elliptic_curve.sage N` where N is your target value (e.g., `sage elliptic_curve.sage 4`). The script will output the torsion order, rank, and generators of the associated elliptic curve, search for a valid solution, and display the smallest integer solution along with verification that a/(b+c) + b/(a+c) + c/(a+b) equals N. With logging enabled, you'll see detailed progress tracking throughout the solving process, including which multiplier and torsion adjustments are being tested.


## Variable Names

| Variable Name | Purpose |
|--------------|---------|
| `target_value (N)` | The target sum N that we're trying to achieve in the equation a/(b+c) + b/(a+c) + c/(a+b) = N |
| `logger` | Logging object for tracking program execution and debugging |
| `polynomial_ring` | Polynomial ring over rational numbers with three variables |
| `var_a`, `var_b`, `var_c` | Symbolic variables representing the three unknowns in our equation |
| `cubic_equation` | The cubic polynomial derived from the original problem |
| `elliptic_curve` | The elliptic curve constructed from the cubic equation |
| `weierstrass_model` | Short Weierstrass form of the elliptic curve (y² = x³ + ax² + bx + c) |
| `morphism_to_cubic` | Morphism mapping from elliptic curve to the original cubic |
| `inverse_morphism` | Inverse morphism mapping points back to the cubic equation coordinates |
| `to_weierstrass` | Isomorphism from the original elliptic curve to Weierstrass form |
| `from_weierstrass` | Isomorphism from Weierstrass form back to original curve |
| `weierstrass_poly` | The polynomial x³ + a₂x² + a₄x + a₆ defining the Weierstrass curve |
| `root_values` | List of x-coordinates where the curve intersects the x-axis |
| `egg_cutoff` | Maximum x-coordinate defining the "egg" region (bounded part of curve) |
| `curve_rank` | Rank of the elliptic curve (number of independent rational points) |
| `torsion_order` | Order of the torsion subgroup (finite points on the curve) |
| `curve_generators` | Generator points that produce all rational points on the curve |
| `valid_generators` | List of generators whose x-coordinate is within the egg region |
| `primary_generator` | The selected generator point used to find solutions |
| `torsion_points` | Complete list of torsion points (finite order points) on the curve |
| `multiplier` | Integer m indicating how many times the generator has been added (m*G) |
| `current_point` | The point being tested (equals multiplier × primary_generator) |
| `solution_found` | Boolean flag indicating whether a valid solution has been found |
| `candidate_solution` | Potential solution point being checked for positive coordinates |
| `torsion_pt` | Individual torsion point being tested in the adjustment loop |
| `adjusted_point` | Current point plus a torsion point adjustment |
| `test_solution` | Solution coordinates after applying torsion adjustment |
| `solution_point` | Final valid solution point with positive coordinates |
| `common_denominator` | GCD of denominators used to scale solution to integers |
| `solution_a` | Final integer value for variable a in the solution |
| `solution_b` | Final integer value for variable b in the solution |
| `solution_c` | Final integer value for variable c in the solution |
| `max_digits` | Maximum number of digits among the three solution values |
| `sum_expression` | Calculated value of a/(b+c) + b/(a+c) + c/(a+b) for verification |

## Fruit Problem Solution Complexity for N ∈ [1, 200]

| N | m | # digits | | N | m | # digits | | N | m | # digits |
|---|---|---:|---|---|---|---:|---|---|---|---:|
| 4 | 9 | 81 | | 48 | 311 | 418086 | | 136 | 65 | 26942 |
| 6 | 11 | 134 | | 58 | 221 | 244860 | | 146 | 307 | 259164 |
| 10 | 13 | 190 | | 60 | 61 | 9188 | | 156 | 353 | 12046628 |
| 12 | 35 | 2707 | | 66 | 107 | 215532 | | 158 | 1211 | 15097279 |
| 14 | 47 | 1876 | | 76 | 65 | 23662 | | 162 | 457 | 1265063 |
| 16 | 11 | 414 | | 82 | 157 | 85465 | | 178 | 2945 | 398605460 |
| 18 | 49 | 10323 | | 92 | 321 | 252817 | | 182 | 853 | 2828781 |
| 24 | 107 | 33644 | | 102 | 423 | 625533 | | 184 | 851 | 20770896 |
| 28 | 121 | 81853 | | 112 | 223 | 935970 | | 186 | 643 | 5442988 |
| 32 | 65 | 14836 | | 116 | 101 | 112519 | | 196 | 701 | 11323026 |
| 38 | 659 | 1584369 | | 126 | 75 | 196670 | | 198 | 121 | 726373 |
| 42 | 419 | 886344 | | 130 | 707 | 8572242 | | 200 | 2957 | 71225279 |
| 46 | 201 | 198771 | | 132 | 461 | 3607937 | | | | |

**Table Description**: The maximum number of digits in the minimal integer solution (a, b, c) for the Fruit Problem equation a/(b+c) + b/(a+c) + c/(a+b) = N, showing the multiplier m required to find the solution and the resulting digit count for N values from 1 to 200 where solutions exist.
