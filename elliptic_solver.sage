import sys
import logging

# Configure logging
logging.basicConfig(level=logging.INFO, format='%(levelname)s: %(message)s')
logger = logging.getLogger(__name__)

# Get input parameter
target_value = int(sys.argv[1])
logger.info(f"Starting elliptic curve solver for N={target_value}")

# Create elliptic curve from cubic equation
logger.info("Setting up polynomial ring and cubic equation")
polynomial_ring.<var_a, var_b, var_c> = QQ[]
cubic_equation = (var_a*(var_a+var_c)*(var_a+var_b) + 
                  var_b*(var_b+var_c)*(var_a+var_b) + 
                  var_c*(var_b+var_c)*(var_a+var_c) - 
                  target_value*(var_a+var_b)*(var_a+var_c)*(var_b+var_c))

logger.info("Creating elliptic curve from cubic")
elliptic_curve = EllipticCurve_from_cubic(cubic_equation, morphism=False)
morphism_to_cubic = EllipticCurve_from_cubic(cubic_equation, morphism=True)
inverse_morphism = morphism_to_cubic.inverse()

# Convert to short Weierstrass form
logger.info("Converting to short Weierstrass form")
weierstrass_model = elliptic_curve.short_weierstrass_model()
to_weierstrass = elliptic_curve.isomorphism_to(weierstrass_model)
from_weierstrass = weierstrass_model.isomorphism_to(elliptic_curve)

# Calculate egg boundary cutoff
logger.info("Calculating egg boundary cutoff point")
weierstrass_poly = (x^3 + weierstrass_model.a2()*x^2 + 
                    weierstrass_model.a4()*x + weierstrass_model.a6())
root_values = [root_x for root_x, _ in weierstrass_poly.roots()]
egg_cutoff = max(root_values)
logger.info(f"Egg cutoff value: {egg_cutoff}")

# Analyze curve properties
curve_rank = weierstrass_model.rank()
torsion_order = weierstrass_model.torsion_order()
curve_generators = weierstrass_model.gens()

logger.info(f"Curve properties:")
logger.info(f"  - Torsion order: {torsion_order}")
logger.info(f"  - Rank: {curve_rank}")
logger.info(f"  - Generators: {curve_generators}")
print()

# Check solvability based on rank
if curve_rank == 0:
    logger.error("Elliptic curve has rank 0 - no rational points of infinite order")
    sys.exit("No solution exists")

if curve_rank > 1:
    logger.info("Elliptic curve has rank > 1, checking for generators on the egg")
    valid_generators = [gen for gen in curve_generators if gen[0] < egg_cutoff]
    
    if valid_generators:
        logger.info(f"Found {len(valid_generators)} generator(s) on the egg: {valid_generators}")
        primary_generator = valid_generators[0]
    else:
        logger.error("No generators lie on the egg region")
        sys.exit("Problem not solvable - no valid generators")
else:
    logger.info("Elliptic curve has rank 1")
    primary_generator = curve_generators[0]
    
    if primary_generator[0] >= egg_cutoff:
        logger.error(f"Generator x-coordinate {primary_generator[0]} exceeds cutoff {egg_cutoff}")
        sys.exit("Generator does not lie on egg, not solvable")
    logger.info(f"Generator {primary_generator} lies on egg, problem is solvable")

# Find solution with all positive coordinates
logger.info("Searching for solution with positive coordinates...")
torsion_points = weierstrass_model.torsion_points()
logger.info(f"Found {len(torsion_points)} torsion points to test")

multiplier = 1
current_point = primary_generator
solution_found = False

while True:
    # Check current point
    candidate_solution = inverse_morphism(from_weierstrass(current_point))
    
    if candidate_solution[0] > 0 and candidate_solution[1] > 0:
        logger.info(f"Found positive solution at multiplier m={multiplier}")
        solution_point = candidate_solution
        break
    
    # Try adding torsion points
    logger.debug(f"Multiplier {multiplier}: checking {len(torsion_points)} torsion adjustments")
    
    for torsion_pt in torsion_points:
        adjusted_point = current_point + torsion_pt
        test_solution = inverse_morphism(from_weierstrass(adjusted_point))
        
        if test_solution[0] > 0 and test_solution[1] > 0:
            logger.info(f"Found positive solution at m={multiplier} with torsion adjustment {torsion_pt}")
            solution_point = test_solution
            solution_found = True
            break
    
    if solution_found:
        break
    
    # Move to next multiple
    multiplier += 1
    current_point += primary_generator
    
    if multiplier > 1000:  # Safety limit
        logger.error("Exceeded maximum iterations without finding positive solution")
        sys.exit("Could not find positive solution within reasonable bounds")

logger.info(f"Solution search completed at multiplier m={multiplier}")
print(f"\nm = {multiplier}")

# Scale solution to integers
logger.info("Scaling solution to integer values")
common_denominator = gcd(solution_point[0].denom(), solution_point[1].denom())
solution_a = solution_point[0] * common_denominator
solution_b = solution_point[1] * common_denominator
solution_c = solution_point[2] * common_denominator

# Display results
max_digits = max(map(lambda val: len(str(val)), [solution_a, solution_b, solution_c]))

print(f"\nSmallest solution:")
print(f"a = {solution_a}")
print(f"b = {solution_b}")
print(f"c = {solution_c}")
print(f"\nMaximum digits: {max_digits}")

# Verify the sum equation
sum_expression = (solution_a/(solution_b + solution_c) + 
                  solution_b/(solution_a + solution_c) + 
                  solution_c/(solution_a + solution_b))

logger.info(f"Verifying sum equation: {sum_expression}")
print(f"\na/(b+c) + b/(a+c) + c/(a+b) = {sum_expression}")

if sum_expression == target_value:
    logger.info("✓ Solution verified successfully!")
else:
    logger.warning(f"⚠ Sum {sum_expression} does not match target {target_value}")