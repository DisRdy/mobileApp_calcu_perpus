// ─────────────────────────────────────────────────────────────────────────────
// Calculator Page (Task 1)
// Accepts two number inputs and an operator, then displays the result.
// Uses switch-case and separate functions for each operation.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

// ── Arithmetic Functions ─────────────────────────────────────────────────────
// Each operation is a standalone function for clarity and reusability.

/// Adds two numbers and returns the result.
double add(double a, double b) => a + b;

/// Subtracts [b] from [a] and returns the result.
double subtract(double a, double b) => a - b;

/// Multiplies two numbers and returns the result.
double multiply(double a, double b) => a * b;

/// Divides [a] by [b]. Returns `double.infinity` when [b] is zero
/// so the caller can detect and display an error.
double divide(double a, double b) => b == 0 ? double.infinity : a / b;

/// Returns the remainder of [a] divided by [b].
/// Returns `double.infinity` when [b] is zero.
double modulo(double a, double b) => b == 0 ? double.infinity : a % b;

// ── Calculator Page Widget ───────────────────────────────────────────────────

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  State<CalculatorPage> createState() => _CalculatorPageState();
}

class _CalculatorPageState extends State<CalculatorPage> {
  // Controllers for the two number input fields
  final TextEditingController _num1Controller = TextEditingController();
  final TextEditingController _num2Controller = TextEditingController();

  // Currently selected operator (default: +)
  String _selectedOperator = '+';

  // The result string displayed to the user
  String _resultText = '';

  // Whether the last calculation had an error
  bool _isError = false;

  // Available operators for the dropdown
  final List<String> _operators = ['+', '-', '*', '/', '%'];

  // ── Core Calculation Logic ─────────────────────────────────────────────────
  /// Validates input, dispatches to the correct arithmetic function via
  /// switch-case, and updates the result text.
  void _calculate() {
    // --- Input Validation ---
    final String text1 = _num1Controller.text.trim();
    final String text2 = _num2Controller.text.trim();

    // Check for empty fields
    if (text1.isEmpty || text2.isEmpty) {
      setState(() {
        _resultText = 'Please enter both numbers.';
        _isError = true;
      });
      return;
    }

    // Try to parse the inputs as numbers
    final double? num1 = double.tryParse(text1);
    final double? num2 = double.tryParse(text2);

    if (num1 == null || num2 == null) {
      setState(() {
        _resultText = 'Invalid input. Please enter valid numbers.';
        _isError = true;
      });
      return;
    }

    // --- Perform Calculation using switch-case ---
    double result;
    switch (_selectedOperator) {
      case '+':
        result = add(num1, num2);
        break;
      case '-':
        result = subtract(num1, num2);
        break;
      case '*':
        result = multiply(num1, num2);
        break;
      case '/':
        result = divide(num1, num2);
        break;
      case '%':
        result = modulo(num1, num2);
        break;
      default:
        result = 0;
    }

    // --- Handle Division by Zero ---
    if (result == double.infinity || result.isNaN) {
      setState(() {
        _resultText = 'Error: Cannot divide by zero!';
        _isError = true;
      });
      return;
    }

    // --- Format the result nicely ---
    // If the result is a whole number, display without decimals
    final String formattedResult =
        result == result.roundToDouble() && !result.isInfinite
            ? result.toInt().toString()
            : result.toStringAsFixed(2);

    // Format the input numbers the same way
    final String formattedNum1 =
        num1 == num1.roundToDouble() ? num1.toInt().toString() : text1;
    final String formattedNum2 =
        num2 == num2.roundToDouble() ? num2.toInt().toString() : text2;

    setState(() {
      _resultText =
          'Result: $formattedNum1 $_selectedOperator $formattedNum2 = $formattedResult';
      _isError = false;
    });
  }

  @override
  void dispose() {
    _num1Controller.dispose();
    _num2Controller.dispose();
    super.dispose();
  }

  // ── Build UI ───────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final bool isWide = MediaQuery.of(context).size.width > 600;

    return SafeArea(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Center(
          child: Container(
            width: isWide ? 480 : double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 0 : 20,
              vertical: 32,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Header ──────────────────────────────────────────────
                _buildHeader(cs),
                const SizedBox(height: 32),

                // ── Calculator Card ─────────────────────────────────────
                _buildCalculatorCard(cs),

                // ── Result Display ──────────────────────────────────────
                if (_resultText.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  _buildResultCard(cs),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Header with icon and title
  Widget _buildHeader(ColorScheme cs) {
    return Column(
      children: [
        // Gradient icon circle
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [cs.primary, cs.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Icon(Icons.calculate_rounded, size: 44, color: cs.onPrimary),
        ),
        const SizedBox(height: 16),
        Text(
          'Calculator',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: cs.onSurface,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Enter two numbers, pick an operator, and calculate!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            color: cs.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  // ── Main calculator card with inputs, dropdown, and button
  Widget _buildCalculatorCard(ColorScheme cs) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
        child: Column(
          children: [
            // ── First number input
            TextField(
              controller: _num1Controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'First Number',
                hintText: 'e.g. 10',
                prefixIcon:
                    Icon(Icons.looks_one_rounded, color: cs.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                filled: true,
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 20),

            // ── Operator dropdown
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: cs.outlineVariant),
                color: cs.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedOperator,
                  isExpanded: true,
                  icon: Icon(Icons.arrow_drop_down_rounded, color: cs.primary),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: cs.onSurface,
                  ),
                  items: _operators.map((String op) {
                    return DropdownMenuItem<String>(
                      value: op,
                      child: Text(
                        op,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: cs.onSurface,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedOperator = newValue;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ── Second number input
            TextField(
              controller: _num2Controller,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Second Number',
                hintText: 'e.g. 5',
                prefixIcon:
                    Icon(Icons.looks_two_rounded, color: cs.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                filled: true,
                fillColor: cs.surfaceContainerHighest.withValues(alpha: 0.3),
              ),
            ),
            const SizedBox(height: 28),

            // ── Calculate button (full width)
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text(
                  'Calculate',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                ),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Result display card
  Widget _buildResultCard(ColorScheme cs) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: _isError
            ? cs.errorContainer.withValues(alpha: 0.5)
            : cs.primaryContainer.withValues(alpha: 0.5),
        border: Border.all(
          color: _isError
              ? cs.error.withValues(alpha: 0.3)
              : cs.primary.withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          // Icon indicating success or error
          Icon(
            _isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
            color: _isError ? cs.error : cs.primary,
            size: 28,
          ),
          const SizedBox(width: 14),
          // Result text
          Expanded(
            child: Text(
              _resultText,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: _isError ? cs.onErrorContainer : cs.onPrimaryContainer,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
