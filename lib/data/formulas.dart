import 'dart:math';

/// Result class for formula calculations that can hold either a numeric result or an error
class FormulaResult {
  final double? value;
  final String? error;
  final bool isStringResult;
  final String? stringValue;

  FormulaResult.success(
    this.value, {
    this.isStringResult = false,
    this.stringValue,
  }) : error = null;
  FormulaResult.error(this.error)
    : value = null,
      isStringResult = false,
      stringValue = null;

  bool get isValid =>
      error == null && value != null && !value!.isNaN && !value!.isInfinite;
  bool get hasError => error != null;
}

/// Validates input values for formula calculations
class InputValidator {
  static FormulaResult validate(
    double value,
    String fieldName, {
    double? min,
    double? max,
    bool allowNegative = true,
    bool allowZero = true,
    bool allowNaN = false,
  }) {
    if (!allowNaN && value.isNaN) {
      return FormulaResult.error('$fieldName: Invalid number (NaN)');
    }
    if (value.isInfinite) {
      return FormulaResult.error('$fieldName: Value too large');
    }
    if (!allowNegative && value < 0) {
      return FormulaResult.error('$fieldName: Must be non-negative');
    }
    if (!allowZero && value == 0) {
      return FormulaResult.error('$fieldName: Cannot be zero');
    }
    if (min != null && value < min) {
      return FormulaResult.error('$fieldName: Must be at least $min');
    }
    if (max != null && value > max) {
      return FormulaResult.error('$fieldName: Must be at most $max');
    }
    return FormulaResult.success(value);
  }
}

/// Safe mathematical operations with error handling
class MathOps {
  static const double _epsilon = 1e-10;
  static const double _maxValue = 1e308;
  static const double _minValue = 1e-308;

  static double safeDivide(double a, double b) {
    if (b.abs() < _epsilon) {
      return b >= 0 ? double.infinity : double.negativeInfinity;
    }
    double result = a / b;
    return _clamp(result);
  }

  static double safeSqrt(double value) {
    if (value < -_epsilon) {
      return double.nan;
    }
    if (value < 0) return 0; // Handle near-zero negative values
    return sqrt(value);
  }

  static double safeLog(double value) {
    if (value <= 0) return double.nan;
    return log(value);
  }

  static double safePow(double base, double exp) {
    if (base < 0 && exp != exp.floor()) {
      return double
          .nan; // Complex result for negative base with non-integer exponent
    }
    double result = pow(base, exp).toDouble();
    return _clamp(result);
  }

  static double _clamp(double value) {
    if (value.isNaN || value.isInfinite) return value;
    if (value.abs() > _maxValue) {
      return value > 0 ? double.infinity : double.negativeInfinity;
    }
    if (value.abs() < _minValue) return 0;
    return value;
  }

  static int factorial(int n) {
    if (n < 0) return 0;
    if (n <= 1) return 1;
    if (n > 170) return 0; // Prevent overflow
    int result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
      if (result == 0) break; // Overflow protection
    }
    return result;
  }

  static double safeFactorial(num n) {
    if (n < 0 || n != n.floor()) {
      return double.nan;
    }
    return factorial(n.toInt()).toDouble();
  }
}

/// Metadata about a formula variable
class FormulaVariable {
  final String symbol;
  final String name;
  final String unit;

  const FormulaVariable({
    required this.symbol,
    required this.name,
    required this.unit,
  });

  String get display => '$symbol ($name)';
}

/// Extended metadata about a formula
class FormulaInfo {
  final String description;
  final String realWorldUses;
  final String history;
  final List<FormulaVariable> variables;

  const FormulaInfo({
    required this.description,
    required this.realWorldUses,
    required this.history,
    required this.variables,
  });
}

class Formula {
  final String title;
  final String category;

  /// Sub-group inside [category] (for example "Mechanics" under PHYSICS).
  final String subcategory;
  final List<String> inputs;
  final FormulaResult Function(List<double> vars) evaluate;
  final List<void Function(List<double>, FormulaResult)>? validators;
  final FormulaInfo? info;

  Formula({
    required this.title,
    required this.category,
    required this.subcategory,
    required this.inputs,
    required this.evaluate,
    this.validators,
    this.info,
  });

  /// Short display name, the title before the first colon.
  String get name {
    final colon = title.indexOf(':');
    return colon < 0 ? title : title.substring(0, colon).trim();
  }

  /// Equation shown beneath the name, or null when the title has none.
  String? get equation {
    final colon = title.indexOf(':');
    return colon < 0 ? null : title.substring(colon + 1).trim();
  }

  /// Evaluates the formula with full error handling
  FormulaResult evaluateSafe(List<double> vars) {
    // Input count validation
    if (vars.length != inputs.length) {
      return FormulaResult.error(
        'Expected ${inputs.length} inputs, got ${vars.length}',
      );
    }

    // Check for NaN or Infinity in inputs
    for (int i = 0; i < vars.length; i++) {
      if (vars[i].isNaN || vars[i].isInfinite) {
        return FormulaResult.error('Input ${i + 1} is invalid');
      }
    }

    try {
      return evaluate(vars);
    } catch (e) {
      return FormulaResult.error('Calculation error: ${e.toString()}');
    }
  }
}

final List<Formula> allFormulas = [
  // --- PHYSICS ---
  Formula(
    title: "Force: F = m × a",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Mass (kg)", "Accel (m/s²)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1]),
    info: const FormulaInfo(
      description: "Newton's Second Law states that force equals mass times acceleration. It's the fundamental equation of classical mechanics.",
      realWorldUses: "Used in engineering to calculate structural loads, vehicle acceleration, rocket thrust, and sports physics (e.g., kicking a ball).",
      history: "Formulated by Sir Isaac Newton in 1687 in his masterpiece 'Principia Mathematica'. It revolutionized physics and remained unchallenged for over 200 years.",
      variables: [
        FormulaVariable(symbol: "F", name: "Force", unit: "N (Newtons)"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(symbol: "a", name: "Acceleration", unit: "m/s²"),
      ],
    ),
  ),
  Formula(
    title: "Kinematics: v = √(u² + 2as)",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["u (m/s)", "a (m/s²)", "s (m)"],
    evaluate: (v) {
      double result = v[0] * v[0] + 2 * v[1] * v[2];
      if (result < 0) return FormulaResult.error('Negative under square root');
      return FormulaResult.success(MathOps.safeSqrt(result));
    },
    info: const FormulaInfo(
      description: "Calculates final velocity given initial velocity, acceleration, and displacement. Derived from kinematic equations of motion.",
      realWorldUses: "Used in automotive crash analysis, projectile motion, sports analytics, and determining landing speeds for aircraft.",
      history: "Developed from Galileo's experiments in the early 1600s, formalized by Newton in his laws of motion.",
      variables: [
        FormulaVariable(symbol: "v", name: "Final Velocity", unit: "m/s"),
        FormulaVariable(symbol: "u", name: "Initial Velocity", unit: "m/s"),
        FormulaVariable(symbol: "a", name: "Acceleration", unit: "m/s²"),
        FormulaVariable(symbol: "s", name: "Displacement", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Weight: W = m × g",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Mass (kg)", "Gravity (m/s²)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1]),
    info: const FormulaInfo(
      description: "Weight is the force of gravity acting on an object's mass. It varies with gravitational field strength.",
      realWorldUses: "Used in weighing scales, calculating shipping weights, determining load limits for bridges and elevators, and space missions.",
      history: "Newton established that gravity acts equally on all masses. The standard gravity (9.80665 m/s²) was defined by the International Bureau of Weights and Measures.",
      variables: [
        FormulaVariable(symbol: "W", name: "Weight", unit: "N"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(
          symbol: "g",
          name: "Gravitational Acceleration",
          unit: "m/s²",
        ),
      ],
    ),
  ),
  Formula(
    title: "Work Done: W = F × d",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Force (N)", "Dist (m)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1]),
    info: const FormulaInfo(
      description: "Work is energy transferred when a force moves an object over a distance. Only the component of force parallel to displacement counts.",
      realWorldUses: "Used in calculating energy consumption, crane operations, pushing objects, and understanding engine performance.",
      history: "The concept was formalized by Gaspard-Gustave de Coriolis in 1826. The unit 'joule' was named after James Prescott Joule.",
      variables: [
        FormulaVariable(symbol: "W", name: "Work", unit: "J (Joules)"),
        FormulaVariable(symbol: "F", name: "Force", unit: "N"),
        FormulaVariable(symbol: "d", name: "Distance", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Power: P = W / t",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Work (J)", "Time (s)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Time cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0], v[1]));
    },
    info: const FormulaInfo(
      description: "Power is the rate at which work is done or energy is transferred. It determines how quickly tasks can be completed.",
      realWorldUses: "Used to compare engine performance, household appliances, power plants, and athletes' output. Essential for electric vehicle design.",
      history: "The watt unit was named after James Watt (1736-1819) for his improvements to the steam engine. Horsepower was coined by James Watt to compare engine power to horses.",
      variables: [
        FormulaVariable(symbol: "P", name: "Power", unit: "W (Watts)"),
        FormulaVariable(symbol: "W", name: "Work", unit: "J"),
        FormulaVariable(symbol: "t", name: "Time", unit: "s"),
      ],
    ),
  ),
  Formula(
    title: "Momentum: p = m × v",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Mass (kg)", "Veloc (m/s)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1]),
    info: const FormulaInfo(
      description: "Linear momentum is the product of mass and velocity. It's a conserved quantity in closed systems.",
      realWorldUses: "Used in collision analysis, vehicle safety design (crumple zones), particle physics, and sports (baseball bat swing, football tackle).",
      history: "Descartes initially proposed the concept, but Newton formalized it in Principia. Conservation of momentum is one of the most fundamental laws in physics.",
      variables: [
        FormulaVariable(symbol: "p", name: "Momentum", unit: "kg·m/s"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(symbol: "v", name: "Velocity", unit: "m/s"),
      ],
    ),
  ),
  Formula(
    title: "Ohm's Law: V = I × R",
    category: "PHYSICS",
    subcategory: "Electricity",
    inputs: ["Current (A)", "Resist (Ω)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1]),
    info: const FormulaInfo(
      description: "Ohm's Law describes the relationship between voltage, current, and resistance in electrical circuits. It's the foundation of electrical engineering.",
      realWorldUses: "Used in designing all electrical circuits, understanding phone charging, LED brightness, and household wiring. Essential for electronics.",
      history: "Discovered by Georg Simon Ohm in 1827. He was initially ridiculed for his mathematical approach, but his law became fundamental. The ohm unit was named in his honor in 1861.",
      variables: [
        FormulaVariable(symbol: "V", name: "Voltage", unit: "V (Volts)"),
        FormulaVariable(symbol: "I", name: "Current", unit: "A (Amperes)"),
        FormulaVariable(symbol: "R", name: "Resistance", unit: "Ω (Ohms)"),
      ],
    ),
  ),
  Formula(
    title: "Pressure: P = F / A",
    category: "PHYSICS",
    subcategory: "Matter & Fluids",
    inputs: ["Force (N)", "Area (m²)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Area cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0], v[1]));
    },
    info: const FormulaInfo(
      description: "Pressure is force distributed over an area. Higher pressure with same force comes from smaller contact area.",
      realWorldUses: "Used in hydraulic systems, knife sharpening (sharper = smaller area), shoe design, tire pressure, and scuba diving.",
      history: "Blaise Pascal (1623-1662) established the principles of fluid pressure. The pascal (Pa) unit was named after him in 1971.",
      variables: [
        FormulaVariable(symbol: "P", name: "Pressure", unit: "Pa (Pascals)"),
        FormulaVariable(symbol: "F", name: "Force", unit: "N"),
        FormulaVariable(symbol: "A", name: "Area", unit: "m²"),
      ],
    ),
  ),
  Formula(
    title: "Density: ρ = m / V",
    category: "PHYSICS",
    subcategory: "Matter & Fluids",
    inputs: ["Mass (kg)", "Vol (m³)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Volume cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0], v[1]));
    },
    info: const FormulaInfo(
      description: "Density is mass per unit volume. It determines whether objects float or sink in fluids.",
      realWorldUses: "Used in material selection, ship design, oil spill response, brewing (wort gravity), and gem identification.",
      history: "Archimedes discovered the principle of buoyancy while taking a bath (c. 250 BCE). He reportedly ran naked through the streets shouting 'Eureka!'",
      variables: [
        FormulaVariable(symbol: "ρ", name: "Density", unit: "kg/m³"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(symbol: "V", name: "Volume", unit: "m³"),
      ],
    ),
  ),
  Formula(
    title: "Speed: s = d / t",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Dist (m)", "Time (s)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Time cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0], v[1]));
    },
    info: const FormulaInfo(
      description: "Speed is the rate at which an object covers distance. Unlike velocity, it doesn't consider direction.",
      realWorldUses: "Used in GPS navigation, sports timing, traffic analysis, and calculating travel times. Speed cameras use this principle.",
      history: "Galileo was first to measure speed scientifically in the early 1600s. The concept evolved from ancient observations of motion.",
      variables: [
        FormulaVariable(symbol: "s", name: "Speed", unit: "m/s"),
        FormulaVariable(symbol: "d", name: "Distance", unit: "m"),
        FormulaVariable(symbol: "t", name: "Time", unit: "s"),
      ],
    ),
  ),
  Formula(
    title: "Kinetic Energy: KE = ½mv²",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Mass (kg)", "Veloc (m/s)"],
    evaluate: (v) => FormulaResult.success(0.5 * v[0] * v[1] * v[1]),
    info: const FormulaInfo(
      description: "Kinetic energy is the energy of motion. The ½ factor comes from integrating velocity over time during acceleration.",
      realWorldUses: "Used in crash test simulations, roller coaster design, particle accelerators, and calculating stopping distances for vehicles.",
      history: "Gottfried Wilhelm Leibniz introduced the concept of 'vis viva' (living force) in 1689. Gaspard-Gustave de Coriolis later formalized the ½mv² form.",
      variables: [
        FormulaVariable(symbol: "KE", name: "Kinetic Energy", unit: "J"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(symbol: "v", name: "Velocity", unit: "m/s"),
      ],
    ),
  ),
  Formula(
    title: "Potential Energy: PE = mgh",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Mass (kg)", "Gravity (m/s²)", "Height (m)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1] * v[2]),
    info: const FormulaInfo(
      description: "Gravitational potential energy is energy stored due to an object's position in a gravitational field.",
      realWorldUses: "Used in hydroelectric dams, pendulum clocks, bungee jumping, and calculating satellite orbital energy.",
      history: "The concept was developed through the work of Galileo, Newton, and was formalized by Lord Kelvin in the 19th century.",
      variables: [
        FormulaVariable(symbol: "PE", name: "Potential Energy", unit: "J"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(symbol: "g", name: "Gravity", unit: "m/s²"),
        FormulaVariable(symbol: "h", name: "Height", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Electric Power: P = V² / R",
    category: "PHYSICS",
    subcategory: "Electricity",
    inputs: ["Voltage (V)", "Resist (Ω)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Resistance cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0] * v[0], v[1]));
    },
    info: const FormulaInfo(
      description: "Electrical power in a circuit equals voltage squared divided by resistance. Derived from Ohm's Law and P=IV.",
      realWorldUses: "Used in designing circuits, calculating phone charging time, understanding light bulb brightness, and power grid design.",
      history: "Derived from Ohm's Law (1827) and Joule's Law (1841). James Prescott Joule discovered the relationship between electrical and heat energy.",
      variables: [
        FormulaVariable(symbol: "P", name: "Power", unit: "W"),
        FormulaVariable(symbol: "V", name: "Voltage", unit: "V"),
        FormulaVariable(symbol: "R", name: "Resistance", unit: "Ω"),
      ],
    ),
  ),

  // --- CHEMISTRY ---
  Formula(
    title: "Ideal Gas: P = nRT / V",
    category: "CHEMISTRY",
    subcategory: "Gases",
    inputs: ["n (mol)", "T (K)", "V (m³)"],
    evaluate: (v) {
      if (v[2] == 0) return FormulaResult.error('Volume cannot be zero');
      return FormulaResult.success(
        MathOps.safeDivide(v[0] * 8.314 * v[1], v[2]),
      );
    },
    info: const FormulaInfo(
      description: "The ideal gas law relates pressure, volume, temperature, and amount of gas. It assumes ideal behavior (no intermolecular forces).",
      realWorldUses: "Used in chemical engineering, weather forecasting, scuba diving gas calculations, and understanding respiratory mechanics.",
      history: "Émile Clapeyron combined Boyle's (1662), Charles's (1787), and Avogadro's (1811) laws into a single equation in 1834.",
      variables: [
        FormulaVariable(symbol: "P", name: "Pressure", unit: "Pa"),
        FormulaVariable(symbol: "n", name: "Moles", unit: "mol"),
        FormulaVariable(
          symbol: "R",
          name: "Gas Constant",
          unit: "8.314 J/(mol·K)",
        ),
        FormulaVariable(symbol: "T", name: "Temperature", unit: "K"),
        FormulaVariable(symbol: "V", name: "Volume", unit: "m³"),
      ],
    ),
  ),
  Formula(
    title: "Molarity: M = n / V",
    category: "CHEMISTRY",
    subcategory: "Solutions",
    inputs: ["Moles (mol)", "Vol (L)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Volume cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0], v[1]));
    },
    info: const FormulaInfo(
      description: "Molarity is the most common measure of concentration, expressing moles of solute per liter of solution.",
      realWorldUses: "Used in titrations, preparing chemical solutions, IV fluids in medicine, and laboratory chemistry.",
      history: "The concept developed from mole theory. The term 'molar' comes from Latin 'moles' meaning 'mass'.",
      variables: [
        FormulaVariable(symbol: "M", name: "Molarity", unit: "mol/L (M)"),
        FormulaVariable(symbol: "n", name: "Moles of solute", unit: "mol"),
        FormulaVariable(symbol: "V", name: "Volume", unit: "L"),
      ],
    ),
  ),
  Formula(
    title: "Moles: n = m / M",
    category: "CHEMISTRY",
    subcategory: "Solutions",
    inputs: ["Mass (g)", "Molar Mass (g/mol)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Molar mass cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0], v[1]));
    },
    info: const FormulaInfo(
      description: "Calculates the number of moles from mass and molar mass. The mole is the SI base unit for amount of substance.",
      realWorldUses: "Used in stoichiometry, drug dosage calculations, industrial chemical production, and nutrition labels.",
      history: "The mole concept was introduced by Wilhelm Ostwald in 1896. Avogadro's number (6.022×10²³) was determined by Loschmidt, then refined by Millikan and others.",
      variables: [
        FormulaVariable(symbol: "n", name: "Moles", unit: "mol"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "g"),
        FormulaVariable(symbol: "M", name: "Molar Mass", unit: "g/mol"),
      ],
    ),
  ),
  Formula(
    title: "pH: pH = -log[H⁺]",
    category: "CHEMISTRY",
    subcategory: "Energy & Acidity",
    inputs: ["[H⁺] (mol/L)"],
    evaluate: (v) {
      if (v[0] <= 0) {
        return FormulaResult.error('Concentration must be positive');
      }
      double logVal = MathOps.safeLog(v[0]);
      if (logVal.isNaN) {
        return FormulaResult.error('Invalid concentration value');
      }
      return FormulaResult.success(-logVal / ln10);
    },
    info: const FormulaInfo(
      description: "pH measures acidity/basicity on a logarithmic scale. Each unit represents a 10-fold change in hydrogen ion concentration.",
      realWorldUses: "Used in water quality testing, blood pH monitoring, soil analysis, food preservation, and swimming pool maintenance.",
      history: "Introduced by Søren Sørensen in 1909 while working at Carlsberg Laboratory. The 'p' prefix stands for 'potenz' (German for power) or 'negative log'.",
      variables: [
        FormulaVariable(symbol: "pH", name: "pH Scale", unit: "dimensionless"),
        FormulaVariable(
          symbol: "[H⁺]",
          name: "Hydrogen ion concentration",
          unit: "mol/L",
        ),
      ],
    ),
  ),
  Formula(
    title: "Enthalpy: Q = mcΔT",
    category: "CHEMISTRY",
    subcategory: "Energy & Acidity",
    inputs: ["Mass (g)", "SpecHeat (J/gK)", "ΔT (K)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1] * v[2]),
    info: const FormulaInfo(
      description: "Heat enthalpy change equals mass times specific heat capacity times temperature change. Used in calorimetry.",
      realWorldUses: "Used in calorimetry experiments, designing heat exchangers, cooking science, and understanding climate change.",
      history: "The term 'enthalpy' was coined by Heike Kamerlingh Onnes in 1909. Specific heat capacities were first measured by Joseph Black in the 1760s.",
      variables: [
        FormulaVariable(symbol: "Q", name: "Heat", unit: "J"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "g"),
        FormulaVariable(symbol: "c", name: "Specific Heat", unit: "J/(g·K)"),
        FormulaVariable(symbol: "ΔT", name: "Temperature Change", unit: "K"),
      ],
    ),
  ),
  Formula(
    title: "Charles's Law: V₂ = V₁T₂ / T₁",
    category: "CHEMISTRY",
    subcategory: "Gases",
    inputs: ["V₁", "T₁ (K)", "T₂ (K)"],
    evaluate: (v) {
      if (v[1] == 0) {
        return FormulaResult.error('Initial temperature cannot be zero');
      }
      if (v[1] < 0) {
        return FormulaResult.error('Temperature must be positive (Kelvin)');
      }
      return FormulaResult.success(MathOps.safeDivide(v[0] * v[2], v[1]));
    },
    info: const FormulaInfo(
      description: "Charles's Law states that volume of a gas is directly proportional to its temperature (in Kelvin) at constant pressure.",
      realWorldUses: "Used in hot air balloons, weather balloons, gas thermometers, and understanding lung expansion.",
      history: "Discovered by Jacques Charles in 1787. He was also the first to use hydrogen in balloons (1783).",
      variables: [
        FormulaVariable(symbol: "V₁", name: "Initial Volume", unit: "L"),
        FormulaVariable(symbol: "V₂", name: "Final Volume", unit: "L"),
        FormulaVariable(symbol: "T₁", name: "Initial Temperature", unit: "K"),
        FormulaVariable(symbol: "T₂", name: "Final Temperature", unit: "K"),
      ],
    ),
  ),
  Formula(
    title: "Boyle's Law: P₂ = P₁V₁ / V₂",
    category: "CHEMISTRY",
    subcategory: "Gases",
    inputs: ["P₁", "V₁", "V₂"],
    evaluate: (v) {
      if (v[2] == 0) return FormulaResult.error('Final volume cannot be zero');
      return FormulaResult.success(MathOps.safeDivide(v[0] * v[1], v[2]));
    },
    info: const FormulaInfo(
      description: "Boyle's Law states that pressure of a gas is inversely proportional to its volume at constant temperature.",
      realWorldUses: "Used in scuba diving (Boyle's law explains ascending dangers), syringes, bicycle pumps, and vacuum systems.",
      history: "Discovered by Robert Boyle in 1662. He published 'The Sceptical Chymist' which challenged Aristotelian element theory.",
      variables: [
        FormulaVariable(symbol: "P₁", name: "Initial Pressure", unit: "Pa"),
        FormulaVariable(symbol: "P₂", name: "Final Pressure", unit: "Pa"),
        FormulaVariable(symbol: "V₁", name: "Initial Volume", unit: "L"),
        FormulaVariable(symbol: "V₂", name: "Final Volume", unit: "L"),
      ],
    ),
  ),

  // --- MATH: COORDINATE GEOMETRY ---
  Formula(
    title: "Distance: √((x₂-x₁)² + (y₂-y₁)²)",
    category: "MATH",
    subcategory: "Geometry",
    inputs: ["x1", "y1", "x2", "y2"],
    evaluate: (v) {
      double dx = v[2] - v[0];
      double dy = v[3] - v[1];
      return FormulaResult.success(MathOps.safeSqrt(dx * dx + dy * dy));
    },
    info: const FormulaInfo(
      description: "The Euclidean distance formula calculates the straight-line distance between two points in a plane using the Pythagorean theorem.",
      realWorldUses: "Used in GPS navigation, computer graphics, robotics path planning, and measuring distances on maps.",
      history: "Derived from Pythagoras's theorem (c. 570-495 BCE). Euclid formalized distance in his 'Elements' around 300 BCE.",
      variables: [
        FormulaVariable(
          symbol: "x₁, y₁",
          name: "First point coordinates",
          unit: "",
        ),
        FormulaVariable(
          symbol: "x₂, y₂",
          name: "Second point coordinates",
          unit: "",
        ),
      ],
    ),
  ),
  Formula(
    title: "Line Slope: (y₂-y₁) / (x₂-x₁)",
    category: "MATH",
    subcategory: "Geometry",
    inputs: ["x1", "y1", "x2", "y2"],
    evaluate: (v) {
      double dx = v[2] - v[0];
      if (dx == 0) {
        return FormulaResult.error('Vertical line (undefined slope)');
      }
      return FormulaResult.success(MathOps.safeDivide(v[3] - v[1], dx));
    },
    info: const FormulaInfo(
      description: "Slope measures the steepness and direction of a line. Positive slope goes up, negative goes down, zero is horizontal, undefined is vertical.",
      realWorldUses: "Used in civil engineering (road grades), economics (supply/demand curves), physics (velocity-time graphs), and sports analytics.",
      history: "The concept of slope evolved from Cartesian geometry developed by René Descartes and Pierre de Fermat in the 1630s.",
      variables: [
        FormulaVariable(symbol: "m", name: "Slope", unit: ""),
        FormulaVariable(symbol: "x₁, y₁", name: "First point", unit: ""),
        FormulaVariable(symbol: "x₂, y₂", name: "Second point", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Midpoint: ((x₁+x₂)/2, (y₁+y₂)/2)",
    category: "MATH",
    subcategory: "Geometry",
    inputs: ["x1", "y1", "x2", "y2"],
    evaluate: (v) {
      double mx = (v[0] + v[2]) / 2;
      double my = (v[1] + v[3]) / 2;
      return FormulaResult.success(
        0,
        isStringResult: true,
        stringValue: '(${_format(mx)}, ${_format(my)})',
      );
    },
    info: const FormulaInfo(
      description: "The midpoint formula finds the exact center point between two coordinates in a plane.",
      realWorldUses: "Used in computer graphics (centers), navigation waypoints, architectural design, and game development.",
      history: "Derived from the average concept in statistics, formalized with Cartesian coordinates by Descartes.",
      variables: [
        FormulaVariable(symbol: "M", name: "Midpoint", unit: ""),
        FormulaVariable(symbol: "x₁, y₁", name: "First point", unit: ""),
        FormulaVariable(symbol: "x₂, y₂", name: "Second point", unit: ""),
      ],
    ),
  ),

  // --- MATH: ALGEBRA ---
  Formula(
    title: "Quadratic Pos Root",
    category: "MATH",
    subcategory: "Algebra",
    inputs: ["a", "b", "c"],
    evaluate: (v) {
      if (v[0] == 0) {
        return FormulaResult.error('Coefficient "a" cannot be zero');
      }
      double discriminant = v[1] * v[1] - 4 * v[0] * v[2];
      if (discriminant < 0) {
        return FormulaResult.error('No real roots (discriminant < 0)');
      }
      return FormulaResult.success(
        MathOps.safeDivide(-v[1] + MathOps.safeSqrt(discriminant), 2 * v[0]),
      );
    },
    info: const FormulaInfo(
      description: "The quadratic formula solves any quadratic equation ax² + bx + c = 0. This is the positive root (using +√).",
      realWorldUses: "Used in projectile motion, optimization problems, finance (NPV), engineering design, and computer graphics.",
      history: "Babylonian mathematicians solved quadratic equations around 2000 BCE. The complete formula was derived by al-Khwarizmi in 820 CE (the word 'algorithm' comes from his name).",
      variables: [
        FormulaVariable(symbol: "a", name: "Coefficient of x²", unit: ""),
        FormulaVariable(symbol: "b", name: "Coefficient of x", unit: ""),
        FormulaVariable(symbol: "c", name: "Constant term", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Quadratic Neg Root",
    category: "MATH",
    subcategory: "Algebra",
    inputs: ["a", "b", "c"],
    evaluate: (v) {
      if (v[0] == 0) {
        return FormulaResult.error('Coefficient "a" cannot be zero');
      }
      double discriminant = v[1] * v[1] - 4 * v[0] * v[2];
      if (discriminant < 0) {
        return FormulaResult.error('No real roots (discriminant < 0)');
      }
      return FormulaResult.success(
        MathOps.safeDivide(-v[1] - MathOps.safeSqrt(discriminant), 2 * v[0]),
      );
    },
    info: const FormulaInfo(
      description: "The quadratic formula's negative root. Quadratic equations have up to two solutions - this is the second one.",
      realWorldUses: "Used alongside the positive root in physics (projectile paths), engineering (resonance frequencies), and economics.",
      history: "Same as positive root - derived by al-Khwarizmi. The ± symbol was introduced by François Viète in 1593.",
      variables: [
        FormulaVariable(symbol: "a", name: "Coefficient of x²", unit: ""),
        FormulaVariable(symbol: "b", name: "Coefficient of x", unit: ""),
        FormulaVariable(symbol: "c", name: "Constant term", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Circle Area: A = π × r²",
    category: "MATH",
    subcategory: "Geometry",
    inputs: ["Radius (r)"],
    evaluate: (v) {
      if (v[0] < 0) return FormulaResult.error('Radius cannot be negative');
      return FormulaResult.success(pi * v[0] * v[0]);
    },
    info: const FormulaInfo(
      description: "The area of a circle equals pi times radius squared. This is one of the most famous formulas in mathematics.",
      realWorldUses: "Used in calculating land areas, pizza sizes (value optimization), wheel design, and circular architecture.",
      history: "Archimedes proved this formula around 250 BCE using the 'method of exhaustion'. Pi (π) was first used by William Jones in 1706.",
      variables: [
        FormulaVariable(symbol: "A", name: "Area", unit: "πr²"),
        FormulaVariable(symbol: "π", name: "Pi", unit: "≈ 3.14159"),
        FormulaVariable(symbol: "r", name: "Radius", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Combinations: nCr",
    category: "MATH",
    subcategory: "Combinatorics",
    inputs: ["n", "r"],
    evaluate: (v) {
      int n = v[0].floor();
      int r = v[1].floor();
      if (n < 0 || r < 0) {
        return FormulaResult.error('Values must be non-negative');
      }
      if (r > n) return FormulaResult.error('r cannot be greater than n');
      double result =
          MathOps.safeFactorial(n) /
          (MathOps.safeFactorial(r) * MathOps.safeFactorial(n - r));
      if (result.isNaN || result.isInfinite) {
        return FormulaResult.error('Result too large');
      }
      return FormulaResult.success(result);
    },
    info: const FormulaInfo(
      description: "Combinations count ways to select r items from n items where order doesn't matter. Written as 'n choose r'.",
      realWorldUses: "Used in lottery probability, team selection, card games, and statistical sampling.",
      history: "Blaise Pascal developed the binomial coefficients triangle in 1653. The notation nCr was introduced by Euler.",
      variables: [
        FormulaVariable(symbol: "n", name: "Total items", unit: ""),
        FormulaVariable(symbol: "r", name: "Items to choose", unit: ""),
        FormulaVariable(symbol: "nCr", name: "Combinations", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Permutations: nPr",
    category: "MATH",
    subcategory: "Combinatorics",
    inputs: ["n", "r"],
    evaluate: (v) {
      int n = v[0].floor();
      int r = v[1].floor();
      if (n < 0 || r < 0) {
        return FormulaResult.error('Values must be non-negative');
      }
      if (r > n) return FormulaResult.error('r cannot be greater than n');
      double result = MathOps.safeFactorial(n) / MathOps.safeFactorial(n - r);
      if (result.isNaN || result.isInfinite) {
        return FormulaResult.error('Result too large');
      }
      return FormulaResult.success(result);
    },
    info: const FormulaInfo(
      description: "Permutations count ways to arrange r items from n items where order matters. More restrictive than combinations.",
      realWorldUses: "Used in password complexity, race rankings, scheduling problems, and lock combinations.",
      history: "Developed alongside combinations by mathematicians like Bernoulli and Leibniz in the 17th-18th centuries.",
      variables: [
        FormulaVariable(symbol: "n", name: "Total items", unit: ""),
        FormulaVariable(symbol: "r", name: "Items to arrange", unit: ""),
        FormulaVariable(symbol: "nPr", name: "Permutations", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Hypotenuse: c = √(a² + b²)",
    category: "MATH",
    subcategory: "Geometry",
    inputs: ["a", "b"],
    evaluate: (v) =>
        FormulaResult.success(MathOps.safeSqrt(v[0] * v[0] + v[1] * v[1])),
    info: const FormulaInfo(
      description: "The Pythagorean theorem states that in a right triangle, the square of the hypotenuse equals the sum of squares of the other two sides.",
      realWorldUses: "Used in construction (3-4-5 triangle), navigation, computer graphics, and any situation involving right angles.",
      history: "Named after Pythagoras (c. 570-495 BCE), but was known to Babylonians and Indians centuries earlier. Over 400 proofs exist - Einstein found one at age 12!",
      variables: [
        FormulaVariable(symbol: "c", name: "Hypotenuse", unit: ""),
        FormulaVariable(symbol: "a", name: "First leg", unit: ""),
        FormulaVariable(symbol: "b", name: "Second leg", unit: ""),
      ],
    ),
  ),

  // --- MATH: MATRICES & VECTORS ---
  Formula(
    title: "Vector Cross Mag: |a||b|sin(θ)",
    category: "MATH",
    subcategory: "Vectors & Matrices",
    inputs: ["|a|", "|b|", "θ (deg)"],
    evaluate: (v) {
      double angleRad = v[2] * pi / 180;
      return FormulaResult.success(v[0] * v[1] * sin(angleRad));
    },
    info: const FormulaInfo(
      description: "The magnitude of the cross product of two vectors equals the product of their magnitudes times the sine of the angle between them.",
      realWorldUses: "Used in physics (torque), computer graphics (surface normals), robotics, and calculating areas of parallelograms.",
      history: "Vector analysis was developed by Josiah Willard Gibbs and Oliver Heaviside in the 1880s for electromagnetic theory.",
      variables: [
        FormulaVariable(symbol: "|a|", name: "Magnitude of vector a", unit: ""),
        FormulaVariable(symbol: "|b|", name: "Magnitude of vector b", unit: ""),
        FormulaVariable(
          symbol: "θ",
          name: "Angle between vectors",
          unit: "degrees",
        ),
      ],
    ),
  ),
  Formula(
    title: "Dot Product: a · b",
    category: "MATH",
    subcategory: "Vectors & Matrices",
    inputs: ["a1", "a2", "a3", "b1", "b2", "b3"],
    evaluate: (v) =>
        FormulaResult.success(v[0] * v[3] + v[1] * v[4] + v[2] * v[5]),
    info: const FormulaInfo(
      description: "The dot product (scalar product) multiplies corresponding components and sums. It equals |a||b|cos(θ).",
      realWorldUses: "Used in determining if vectors are perpendicular (dot=0), computer graphics (lighting), and physics (work calculation).",
      history: "Introduced by Hermann Grassmann in 1844. William Rowan Hamilton developed the vector system in 1843.",
      variables: [
        FormulaVariable(symbol: "a", name: "Vector a", unit: ""),
        FormulaVariable(symbol: "b", name: "Vector b", unit: ""),
        FormulaVariable(symbol: "a·b", name: "Dot product", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "2x2 Determinant: |A| = ad - bc",
    category: "MATH",
    subcategory: "Vectors & Matrices",
    inputs: ["a", "b", "c", "d"],
    evaluate: (v) => FormulaResult.success(v[0] * v[3] - v[1] * v[2]),
    info: const FormulaInfo(
      description: "The determinant of a 2x2 matrix is ad - bc. It represents the area scaling factor of the linear transformation.",
      realWorldUses: "Used in solving systems of equations, computer graphics (transformations), and checking matrix invertibility.",
      history: "The term 'determinant' was introduced by Gauss in 1801. Matrix theory was developed by Cayley, Hamilton, and Sylvester in the 1850s.",
      variables: [
        FormulaVariable(
          symbol: "a, b, c, d",
          name: "Matrix elements",
          unit: "",
        ),
        FormulaVariable(symbol: "|A|", name: "Determinant", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "3x3 Determinant",
    category: "MATH",
    subcategory: "Vectors & Matrices",
    inputs: ["a1", "b1", "c1", "a2", "b2", "c2", "a3", "b3", "c3"],
    evaluate: (v) {
      return FormulaResult.success(
        v[0] * (v[4] * v[8] - v[5] * v[7]) -
        v[1] * (v[3] * v[8] - v[5] * v[6]) +
        v[2] * (v[3] * v[7] - v[4] * v[6]),
      );
    },
    info: const FormulaInfo(
      description: "The determinant of a 3x3 matrix expands along the first row using cofactors. A non-zero determinant means the matrix is invertible.",
      realWorldUses: "Used in solving 3-variable linear systems, computer graphics projections, circuit analysis (mesh equations), and stability analysis in control systems.",
      history: "Determinants were studied by Leibniz (1693) and later by Seki Takakazu. The modern 3x3 expansion comes from Laplace's cofactor expansion (1772).",
      variables: [
        FormulaVariable(symbol: "a1..c3", name: "Matrix elements", unit: ""),
        FormulaVariable(symbol: "|A|", name: "Determinant", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Heron's Area: √(s(s-a)(s-b)(s-c))",
    category: "MATH",
    subcategory: "Geometry",
    inputs: ["a", "b", "c"],
    evaluate: (v) {
      if (v[0] <= 0 || v[1] <= 0 || v[2] <= 0) {
        return FormulaResult.error('All sides must be positive');
      }
      final s = (v[0] + v[1] + v[2]) / 2;
      final product = s * (s - v[0]) * (s - v[1]) * (s - v[2]);
      if (product < 0) {
        return FormulaResult.error('Triangle inequality violated');
      }
      return FormulaResult.success(MathOps.safeSqrt(product));
    },
    info: const FormulaInfo(
      description: "Heron's formula finds the area of any triangle given all three side lengths. 's' is the semi-perimeter.",
      realWorldUses: "Used in land surveying, architecture (roof trusses), GIS parcel area, and any situation where only side lengths are measurable.",
      history: "Attributed to Hero of Alexandria (c. 60 CE) in 'Metrica'. It predates the more familiar base-height formula when only side lengths are known.",
      variables: [
        FormulaVariable(symbol: "a", name: "Side a", unit: ""),
        FormulaVariable(symbol: "b", name: "Side b", unit: ""),
        FormulaVariable(symbol: "c", name: "Side c", unit: ""),
        FormulaVariable(symbol: "s", name: "Semi-perimeter", unit: ""),
        FormulaVariable(symbol: "A", name: "Area", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Compound Interest: A = P(1+r/n)^(nt)",
    category: "MATH",
    subcategory: "Algebra",
    inputs: ["P", "r (%)", "n", "t (years)"],
    evaluate: (v) {
      if (v[1] < 0 || v[2] <= 0 || v[3] < 0) {
        return FormulaResult.error('Invalid interest inputs');
      }
      final rate = v[1] / 100;
      return FormulaResult.success(
        v[0] * pow(1 + rate / v[2], v[2] * v[3]),
      );
    },
    info: const FormulaInfo(
      description: "Compound interest grows an initial principal P at annual rate r, compounded n times per year over t years. Interest earns interest.",
      realWorldUses: "Used in student loans, savings accounts, retirement planning (401k), mortgage amortization, and investment growth projections.",
      history: "Compound interest tables date to Babylonian clay tablets (c. 2000 BCE). The continuous-compounding limit e^rt was studied by Jacob Bernoulli in 1683.",
      variables: [
        FormulaVariable(symbol: "A", name: "Final amount", unit: ""),
        FormulaVariable(symbol: "P", name: "Principal", unit: ""),
        FormulaVariable(symbol: "r", name: "Annual interest rate", unit: "%"),
        FormulaVariable(symbol: "n", name: "Compounds per year", unit: ""),
        FormulaVariable(symbol: "t", name: "Time", unit: "years"),
      ],
    ),
  ),
  Formula(
    title: "Standard Deviation: σ = √(Σ(x-μ)²/N)",
    category: "MATH",
    subcategory: "Statistics",
    inputs: ["x1", "x2", "x3", "x4", "x5", "mean"],
    evaluate: (v) {
      final mean = v[5];
      double sumSq = 0;
      for (var i = 0; i < 5; i++) {
        final diff = v[i] - mean;
        sumSq += diff * diff;
      }
      return FormulaResult.success(MathOps.safeSqrt(sumSq / 5));
    },
    info: const FormulaInfo(
      description: "Standard deviation measures how spread out values are from their mean. Larger σ means more variability.",
      realWorldUses: "Used in quality control (Six Sigma), finance (stock volatility), education (grading curves), and experimental error analysis.",
      history: "Introduced by Karl Pearson in 1893-1894 as the standard measure of dispersion in biostatistics.",
      variables: [
        FormulaVariable(symbol: "x₁..x₅", name: "Data values", unit: ""),
        FormulaVariable(symbol: "μ", name: "Mean", unit: ""),
        FormulaVariable(symbol: "σ", name: "Standard deviation", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Circular Motion: F = mv²/r",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Mass (kg)", "Velocity (m/s)", "Radius (m)"],
    evaluate: (v) {
      if (v[2] == 0) return FormulaResult.error('Radius cannot be zero');
      return FormulaResult.success(v[0] * v[1] * v[1] / v[2]);
    },
    info: const FormulaInfo(
      description: "Centripetal force keeps an object moving in a circle. It always points toward the center of the circular path.",
      realWorldUses: "Used in roller coaster loop design, vehicle cornering limits, centrifuge separation, satellite orbit mechanics, and banking of roads.",
      history: "Christiaan Huygens derived centripetal force in 1673, published in 'Horologium Oscillatorium', before Newton formalized circular motion.",
      variables: [
        FormulaVariable(symbol: "F", name: "Centripetal force", unit: "N"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(symbol: "v", name: "Tangential velocity", unit: "m/s"),
        FormulaVariable(symbol: "r", name: "Radius of path", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Gravitational Force: F = G·m1·m2/r²",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["m1 (kg)", "m2 (kg)", "r (m)"],
    evaluate: (v) {
      if (v[2] == 0) return FormulaResult.error('Distance cannot be zero');
      return FormulaResult.success(6.674e-11 * v[0] * v[1] / (v[2] * v[2]));
    },
    info: const FormulaInfo(
      description: "Newton's law of universal gravitation: every mass attracts every other mass with force proportional to their masses and inversely proportional to distance squared.",
      realWorldUses: "Used in planetary orbit calculation, satellite launch trajectories, asteroid deflection planning, and weighing Earth's mass.",
      history: "Published by Isaac Newton in 'Principia Mathematica' (1687). The gravitational constant G was measured by Henry Cavendish in 1798.",
      variables: [
        FormulaVariable(symbol: "F", name: "Gravitational force", unit: "N"),
        FormulaVariable(symbol: "G", name: "Gravitational constant", unit: "6.674×10⁻¹¹ N·m²/kg²"),
        FormulaVariable(symbol: "m1", name: "Mass 1", unit: "kg"),
        FormulaVariable(symbol: "m2", name: "Mass 2", unit: "kg"),
        FormulaVariable(symbol: "r", name: "Distance between centers", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Hooke's Law: F = kx",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Spring constant k (N/m)", "Displacement x (m)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1]),
    info: const FormulaInfo(
      description: "The force needed to extend or compress a spring is proportional to the displacement. The negative restoring direction is implicit.",
      realWorldUses: "Used in suspension design, watch springs, trampoline engineering, force sensors, and material elasticity testing.",
      history: "Robert Hooke announced it in 1676 as 'ut tensio, sic vis' (as the extension, so the force) and published it in 1678.",
      variables: [
        FormulaVariable(symbol: "F", name: "Restoring force", unit: "N"),
        FormulaVariable(symbol: "k", name: "Spring constant", unit: "N/m"),
        FormulaVariable(symbol: "x", name: "Displacement from equilibrium", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Simple Pendulum: T = 2π√(L/g)",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Length L (m)", "Gravity g (m/s²)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Gravity cannot be zero');
      if (v[0] < 0) return FormulaResult.error('Length cannot be negative');
      return FormulaResult.success(2 * pi * MathOps.safeSqrt(v[0] / v[1]));
    },
    info: const FormulaInfo(
      description: "The period of a simple pendulum for small oscillations depends only on its length and local gravity, not on mass or amplitude.",
      realWorldUses: "Used in pendulum clocks, seismometers, gravimeters, and demonstrating simple harmonic motion in physics labs.",
      history: "Galileo discovered isochronism (c. 1602). Christiaan Huygens built the first pendulum clock in 1656 and derived the formula.",
      variables: [
        FormulaVariable(symbol: "T", name: "Period", unit: "s"),
        FormulaVariable(symbol: "L", name: "Pendulum length", unit: "m"),
        FormulaVariable(symbol: "g", name: "Gravitational acceleration", unit: "m/s²"),
      ],
    ),
  ),
  Formula(
    title: "Capacitance: C = Q/V",
    category: "PHYSICS",
    subcategory: "Electricity",
    inputs: ["Charge Q (C)", "Voltage V (V)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Voltage cannot be zero');
      return FormulaResult.success(v[0] / v[1]);
    },
    info: const FormulaInfo(
      description: "Capacitance is the amount of electric charge stored per unit of potential difference across a capacitor.",
      realWorldUses: "Used in power supply filtering, touchscreens, DRAM memory cells, camera flash circuits, and signal coupling.",
      history: "The Leyden jar (1745) was the first capacitor. The farad unit was named after Michael Faraday in 1861.",
      variables: [
        FormulaVariable(symbol: "C", name: "Capacitance", unit: "F (Farads)"),
        FormulaVariable(symbol: "Q", name: "Charge", unit: "C (Coulombs)"),
        FormulaVariable(symbol: "V", name: "Voltage", unit: "V (Volts)"),
      ],
    ),
  ),
  Formula(
    title: "Combined Gas Law: T₂ = P₂V₂T₁/(P₁V₁)",
    category: "CHEMISTRY",
    subcategory: "Gases",
    inputs: ["P₁ (Pa)", "V₁ (L)", "T₁ (K)", "P₂ (Pa)", "V₂ (L)"],
    evaluate: (v) {
      if (v[0] == 0 || v[1] == 0) {
        return FormulaResult.error('P1 and V1 cannot be zero');
      }
      // T2 = P2 * V2 * T1 / (P1 * V1)
      return FormulaResult.success(v[3] * v[4] * v[2] / (v[0] * v[1]));
    },
    info: const FormulaInfo(
      description: "The combined gas law relates initial and final states of a gas: P₁V₁/T₁ = P₂V₂/T₂. Useful when pressure, volume and temperature all change.",
      realWorldUses: "Used in weather balloon ascent calculations, scuba tank pressure changes, gas compression in engines, and HVAC system design.",
      history: "Derived from Boyle's, Charles's and Gay-Lussac's laws in the 19th century. It is the most general form of the ideal gas law.",
      variables: [
        FormulaVariable(symbol: "P₁", name: "Initial pressure", unit: "Pa"),
        FormulaVariable(symbol: "V₁", name: "Initial volume", unit: "L"),
        FormulaVariable(symbol: "T₁", name: "Initial temperature", unit: "K"),
        FormulaVariable(symbol: "P₂", name: "Final pressure", unit: "Pa"),
        FormulaVariable(symbol: "V₂", name: "Final volume", unit: "L"),
        FormulaVariable(symbol: "T₂", name: "Final temperature", unit: "K"),
      ],
    ),
  ),
  Formula(
    title: "Bernoulli's Equation: P + ½ρv² + ρgh = const",
    category: "PHYSICS",
    subcategory: "Matter & Fluids",
    inputs: ["Pressure P (Pa)", "Velocity v (m/s)", "Height h (m)", "Density ρ (kg/m³)"],
    evaluate: (v) {
      // Returns the total head (P + ½ρv² + ρgh)
      return FormulaResult.success(
        v[0] + 0.5 * v[3] * v[1] * v[1] + v[3] * 9.81 * v[2],
      );
    },
    info: const FormulaInfo(
      description: "Bernoulli's principle: in a steady, incompressible flow, the sum of pressure energy, kinetic energy and potential energy per unit volume is constant along a streamline.",
      realWorldUses: "Used in airplane wing lift, Venturi flow meters, carburetor design, pipe flow analysis, and spray atomizers.",
      history: "Published by Daniel Bernoulli in 'Hydrodynamica' (1738). The modern form with the kinetic term was derived by Euler in 1752.",
      variables: [
        FormulaVariable(symbol: "P", name: "Static pressure", unit: "Pa"),
        FormulaVariable(symbol: "ρ", name: "Fluid density", unit: "kg/m³"),
        FormulaVariable(symbol: "v", name: "Flow velocity", unit: "m/s"),
        FormulaVariable(symbol: "h", name: "Elevation", unit: "m"),
        FormulaVariable(symbol: "g", name: "Gravity", unit: "m/s²"),
      ],
    ),
  ),
  Formula(
    title: "Young's Modulus: E = σ/ε",
    category: "PHYSICS",
    subcategory: "Matter & Fluids",
    inputs: ["Stress σ (Pa)", "Strain ε (dimensionless)"],
    evaluate: (v) {
      if (v[1] == 0) return FormulaResult.error('Strain cannot be zero');
      return FormulaResult.success(v[0] / v[1]);
    },
    info: const FormulaInfo(
      description: "Young's modulus measures the stiffness of a solid material. It is the ratio of tensile stress to tensile strain in the elastic region.",
      realWorldUses: "Used in selecting materials for bridges, buildings, aircraft, springs, and any structural component under load.",
      history: "Named after Thomas Young (1773-1829), who described the concept in 1807. The modulus is the foundation of solid mechanics.",
      variables: [
        FormulaVariable(symbol: "E", name: "Young's modulus", unit: "Pa (GPa)"),
        FormulaVariable(symbol: "σ", name: "Tensile stress", unit: "Pa"),
        FormulaVariable(symbol: "ε", name: "Tensile strain", unit: "dimensionless"),
      ],
    ),
  ),
  Formula(
    title: "Thermal Conduction: Q = k·A·ΔT/d",
    category: "PHYSICS",
    subcategory: "Thermodynamics",
    inputs: ["k (W/mK)", "Area A (m²)", "ΔT (K)", "Thickness d (m)"],
    evaluate: (v) {
      if (v[3] == 0) return FormulaResult.error('Thickness cannot be zero');
      return FormulaResult.success(v[0] * v[1] * v[2] / v[3]);
    },
    info: const FormulaInfo(
      description: "Fourier's law of heat conduction: heat transfer rate through a material is proportional to area, temperature gradient and thermal conductivity.",
      realWorldUses: "Used in building insulation design, heat sink selection, engine cooling, refrigeration, and thermal management of electronics.",
      history: "Formulated by Joseph Fourier in 1822 in 'Théorie analytique de la chaleur'. It underpins all heat transfer engineering.",
      variables: [
        FormulaVariable(symbol: "Q", name: "Heat transfer rate", unit: "W"),
        FormulaVariable(symbol: "k", name: "Thermal conductivity", unit: "W/(m·K)"),
        FormulaVariable(symbol: "A", name: "Cross-sectional area", unit: "m²"),
        FormulaVariable(symbol: "ΔT", name: "Temperature difference", unit: "K"),
        FormulaVariable(symbol: "d", name: "Thickness", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Lorentz Force: F = q(v×B)",
    category: "PHYSICS",
    subcategory: "Electromagnetism",
    inputs: ["Charge q (C)", "Velocity v (m/s)", "Field B (T)", "Angle θ (deg)"],
    evaluate: (v) {
      final angleRad = v[3] * pi / 180;
      return FormulaResult.success(v[0] * v[1] * v[2] * sin(angleRad));
    },
    info: const FormulaInfo(
      description: "The Lorentz force is the force on a charged particle moving through a magnetic field. Maximum when velocity is perpendicular to the field.",
      realWorldUses: "Used in particle accelerators, mass spectrometers, electric motors, MRI machines, and CRT displays.",
      history: "Hendrik Lorentz derived the force law in 1895. It is a cornerstone of classical electromagnetism and special relativity.",
      variables: [
        FormulaVariable(symbol: "F", name: "Lorentz force", unit: "N"),
        FormulaVariable(symbol: "q", name: "Electric charge", unit: "C"),
        FormulaVariable(symbol: "v", name: "Velocity", unit: "m/s"),
        FormulaVariable(symbol: "B", name: "Magnetic field", unit: "T"),
        FormulaVariable(symbol: "θ", name: "Angle between v and B", unit: "deg"),
      ],
    ),
  ),
  Formula(
    title: "De Broglie Wavelength: λ = h/(mv)",
    category: "PHYSICS",
    subcategory: "Modern Physics",
    inputs: ["Mass m (kg)", "Velocity v (m/s)"],
    evaluate: (v) {
      if (v[0] == 0 || v[1] == 0) {
        return FormulaResult.error('Mass and velocity cannot be zero');
      }
      // h = 6.626e-34 J·s
      return FormulaResult.success(6.626e-34 / (v[0] * v[1]));
    },
    info: const FormulaInfo(
      description: "Louis de Broglie proposed that matter has wave-like properties. The wavelength is inversely proportional to momentum.",
      realWorldUses: "Used in electron microscopy, neutron diffraction, quantum computing, and semiconductor fabrication (lithography).",
      history: "Proposed by Louis de Broglie in 1924 (PhD thesis). Confirmed by Davisson-Germer experiment (1927). Nobel Prize 1929.",
      variables: [
        FormulaVariable(symbol: "λ", name: "Wavelength", unit: "m"),
        FormulaVariable(symbol: "h", name: "Planck's constant", unit: "6.626×10⁻³⁴ J·s"),
        FormulaVariable(symbol: "m", name: "Mass", unit: "kg"),
        FormulaVariable(symbol: "v", name: "Velocity", unit: "m/s"),
      ],
    ),
  ),
  Formula(
    title: "Henderson-Hasselbalch: pH = pKa + log([A⁻]/[HA])",
    category: "CHEMISTRY",
    subcategory: "Energy & Acidity",
    inputs: ["pKa", "[A⁻] (mol/L)", "[HA] (mol/L)"],
    evaluate: (v) {
      if (v[1] <= 0 || v[2] <= 0) {
        return FormulaResult.error('Concentrations must be positive');
      }
      return FormulaResult.success(v[0] + log(v[1] / v[2]) / ln10);
    },
    info: const FormulaInfo(
      description: "Calculates the pH of a buffer solution from the acid dissociation constant pKa and the ratio of conjugate base to weak acid.",
      realWorldUses: "Used in pharmaceutical formulation, blood buffer systems, protein purification, and designing buffer solutions in labs.",
      history: "Derived by Lawrence Henderson (1908) and Karl Hasselbalch (1916) from the acid dissociation equilibrium.",
      variables: [
        FormulaVariable(symbol: "pH", name: "Solution pH", unit: ""),
        FormulaVariable(symbol: "pKa", name: "Acid dissociation constant", unit: ""),
        FormulaVariable(symbol: "[A⁻]", name: "Conjugate base conc.", unit: "mol/L"),
        FormulaVariable(symbol: "[HA]", name: "Weak acid conc.", unit: "mol/L"),
      ],
    ),
  ),
  Formula(
    title: "Nernst Equation: E = E° - (RT/nF)lnQ",
    category: "CHEMISTRY",
    subcategory: "Electrochemistry",
    inputs: ["E° (V)", "T (K)", "n (electrons)", "Q (reaction quotient)"],
    evaluate: (v) {
      if (v[2] == 0 || v[3] <= 0) {
        return FormulaResult.error('n cannot be zero, Q must be positive');
      }
      // R = 8.314, F = 96485
      return FormulaResult.success(v[0] - (8.314 * v[1] / (v[2] * 96485)) * log(v[3]));
    },
    info: const FormulaInfo(
      description: "The Nernst equation relates electrode potential to standard potential, temperature and reaction quotient. Fundamental to electrochemistry.",
      realWorldUses: "Used in battery voltage calculation, pH electrodes, corrosion prediction, fuel cells, and electroplating process control.",
      history: "Derived by Walther Nernst in 1887. It extended thermodynamics to electrochemical cells and earned him the Nobel Prize (1920).",
      variables: [
        FormulaVariable(symbol: "E", name: "Cell potential", unit: "V"),
        FormulaVariable(symbol: "E°", name: "Standard potential", unit: "V"),
        FormulaVariable(symbol: "R", name: "Gas constant", unit: "8.314 J/(mol·K)"),
        FormulaVariable(symbol: "T", name: "Temperature", unit: "K"),
        FormulaVariable(symbol: "n", name: "Electrons transferred", unit: ""),
        FormulaVariable(symbol: "F", name: "Faraday constant", unit: "96485 C/mol"),
        FormulaVariable(symbol: "Q", name: "Reaction quotient", unit: ""),
      ],
    ),
  ),
  Formula(
    title: "Arrhenius: k = A·e^(-Ea/RT)",
    category: "CHEMISTRY",
    subcategory: "Kinetics",
    inputs: ["A (pre-exp)", "Ea (J/mol)", "T (K)"],
    evaluate: (v) {
      if (v[2] <= 0) return FormulaResult.error('Temperature must be positive');
      return FormulaResult.success(v[0] * exp(-v[1] / (8.314 * v[2])));
    },
    info: const FormulaInfo(
      description: "The Arrhenius equation gives the temperature dependence of reaction rate constants. Higher temperature or lower activation energy means faster reactions.",
      realWorldUses: "Used in chemical reactor design, food shelf-life prediction, drug stability studies, and catalyst optimization.",
      history: "Proposed by Svante Arrhenius in 1889. It became the foundation of chemical kinetics and reaction engineering.",
      variables: [
        FormulaVariable(symbol: "k", name: "Rate constant", unit: "varies"),
        FormulaVariable(symbol: "A", name: "Pre-exponential factor", unit: "varies"),
        FormulaVariable(symbol: "Ea", name: "Activation energy", unit: "J/mol"),
        FormulaVariable(symbol: "R", name: "Gas constant", unit: "8.314 J/(mol·K)"),
        FormulaVariable(symbol: "T", name: "Temperature", unit: "K"),
      ],
    ),
  ),
  Formula(
    title: "Beer-Lambert: A = εcl",
    category: "CHEMISTRY",
    subcategory: "Spectroscopy",
    inputs: ["ε (L/mol·cm)", "c (mol/L)", "l (cm)"],
    evaluate: (v) => FormulaResult.success(v[0] * v[1] * v[2]),
    info: const FormulaInfo(
      description: "Beer-Lambert law relates absorbance of light to concentration of a solution. Absorbance is directly proportional to concentration and path length.",
      realWorldUses: "Used in UV-Vis spectrophotometry, water quality testing, DNA quantification, pharmaceutical assay, and colorimetry.",
      history: "August Beer (1852) and Johann Lambert (1760) combined their laws. It is the basis of all quantitative spectrophotometry.",
      variables: [
        FormulaVariable(symbol: "A", name: "Absorbance", unit: "dimensionless"),
        FormulaVariable(symbol: "ε", name: "Molar absorptivity", unit: "L/(mol·cm)"),
        FormulaVariable(symbol: "c", name: "Concentration", unit: "mol/L"),
        FormulaVariable(symbol: "l", name: "Path length", unit: "cm"),
      ],
    ),
  ),
  Formula(
    title: "Reynolds Number: Re = ρvD/μ",
    category: "PHYSICS",
    subcategory: "Matter & Fluids",
    inputs: ["Density ρ (kg/m³)", "Velocity v (m/s)", "Diameter D (m)", "Viscosity μ (Pa·s)"],
    evaluate: (v) {
      if (v[3] == 0) return FormulaResult.error('Viscosity cannot be zero');
      return FormulaResult.success(v[0] * v[1] * v[2] / v[3]);
    },
    info: const FormulaInfo(
      description: "Reynolds number predicts flow regime: laminar (Re<2300), transitional, or turbulent (Re>4000). It is the ratio of inertial to viscous forces.",
      realWorldUses: "Used in pipe flow design, aircraft aerodynamics, blood flow analysis, chemical reactor design, and naval architecture.",
      history: "Introduced by Osborne Reynolds in 1883 through his famous dye experiment in pipe flow.",
      variables: [
        FormulaVariable(symbol: "Re", name: "Reynolds number", unit: "dimensionless"),
        FormulaVariable(symbol: "ρ", name: "Fluid density", unit: "kg/m³"),
        FormulaVariable(symbol: "v", name: "Flow velocity", unit: "m/s"),
        FormulaVariable(symbol: "D", name: "Characteristic length", unit: "m"),
        FormulaVariable(symbol: "μ", name: "Dynamic viscosity", unit: "Pa·s"),
      ],
    ),
  ),
  Formula(
    title: "Torque: τ = r × F",
    category: "PHYSICS",
    subcategory: "Mechanics",
    inputs: ["Force F (N)", "Lever arm r (m)", "Angle θ (deg)"],
    evaluate: (v) {
      final angleRad = v[2] * pi / 180;
      return FormulaResult.success(v[0] * v[1] * sin(angleRad));
    },
    info: const FormulaInfo(
      description: "Torque is the rotational equivalent of force. Maximum torque occurs when force is perpendicular to the lever arm.",
      realWorldUses: "Used in engine output (Nm), bolt tightening (torque wrenches), motor design, robotics joints, and bicycle drivetrains.",
      history: "The concept of torque was developed by Archimedes (lever principle, c. 260 BCE) and formalized by Varignon in 1687.",
      variables: [
        FormulaVariable(symbol: "τ", name: "Torque", unit: "N·m"),
        FormulaVariable(symbol: "r", name: "Lever arm", unit: "m"),
        FormulaVariable(symbol: "F", name: "Applied force", unit: "N"),
        FormulaVariable(symbol: "θ", name: "Angle between r and F", unit: "deg"),
      ],
    ),
  ),
  Formula(
    title: "Coulomb's Law: F = k·q1·q2/r²",
    category: "PHYSICS",
    subcategory: "Electromagnetism",
    inputs: ["q1 (C)", "q2 (C)", "r (m)"],
    evaluate: (v) {
      if (v[2] == 0) return FormulaResult.error('Distance cannot be zero');
      // k = 8.988e9 N·m²/C²
      return FormulaResult.success(8.988e9 * v[0] * v[1] / (v[2] * v[2]));
    },
    info: const FormulaInfo(
      description: "Coulomb's law gives the electrostatic force between two point charges. Like charges repel, opposite charges attract.",
      realWorldUses: "Used in capacitor design, electrostatic precipitators, particle accelerators, and molecular bonding analysis.",
      history: "Charles-Augustin de Coulomb published it in 1785 after experiments with a torsion balance. It mirrors Newton's gravitation.",
      variables: [
        FormulaVariable(symbol: "F", name: "Electrostatic force", unit: "N"),
        FormulaVariable(symbol: "k", name: "Coulomb's constant", unit: "8.988×10⁹ N·m²/C²"),
        FormulaVariable(symbol: "q1", name: "Charge 1", unit: "C"),
        FormulaVariable(symbol: "q2", name: "Charge 2", unit: "C"),
        FormulaVariable(symbol: "r", name: "Distance between charges", unit: "m"),
      ],
    ),
  ),
  Formula(
    title: "Stefan-Boltzmann: P = εσAT⁴",
    category: "PHYSICS",
    subcategory: "Thermodynamics",
    inputs: ["Emissivity ε", "Area A (m²)", "Temp T (K)"],
    evaluate: (v) {
      // σ = 5.670e-8 W/(m²·K⁴)
      return FormulaResult.success(v[0] * 5.670e-8 * v[1] * pow(v[2], 4));
    },
    info: const FormulaInfo(
      description: "Stefan-Boltzmann law: total radiated power from a black body is proportional to the fourth power of absolute temperature.",
      realWorldUses: "Used in spacecraft thermal design, furnace calculations, infrared thermometry, and climate modeling (Earth's energy balance).",
      history: "Josef Stefan (1879) derived it experimentally; Ludwig Boltzmann (1884) derived it from thermodynamics.",
      variables: [
        FormulaVariable(symbol: "P", name: "Radiated power", unit: "W"),
        FormulaVariable(symbol: "ε", name: "Emissivity", unit: "0-1"),
        FormulaVariable(symbol: "σ", name: "Stefan-Boltzmann constant", unit: "5.670×10⁻⁸ W/(m²·K⁴)"),
        FormulaVariable(symbol: "A", name: "Surface area", unit: "m²"),
        FormulaVariable(symbol: "T", name: "Absolute temperature", unit: "K"),
      ],
    ),
  ),
];

/// Format number for display
String _format(double value) {
  if (value.isNaN) return 'NaN';
  if (value.isInfinite) return value > 0 ? '∞' : '-∞';
  if (value == value.roundToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }
  return value
      .toStringAsFixed(4)
      .replaceAll(RegExp(r'0+$'), '')
      .replaceAll(RegExp(r'\.$'), '');
}
