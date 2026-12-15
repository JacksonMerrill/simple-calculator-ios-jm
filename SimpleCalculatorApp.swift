// xcode: set sdk=iOS

import SwiftUI

@main
struct SimpleCalculatorApp: App {
    var body: some Scene {
        WindowGroup {
            CalculatorView()
        }
    }
}

private struct CalculatorView: View {
    @State private var display = "0"
    @State private var storedValue: Double?
    @State private var pendingOperation: String?
    @State private var startsNewNumber = true
    @State private var expression = ""
    @State private var isDarkMode = false

    private let rows: [[String]] = [
        ["AC", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["1/x", "0", ".", "^"],
        ["⌫", "="]
    ]

    var body: some View {
        VStack(spacing: 18) {
            HStack {
                Spacer()
                Button {
                    isDarkMode.toggle()
                } label: {
                    Image(systemName: isDarkMode ? "sun.max.fill" : "moon.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(Color(uiColor: .secondarySystemBackground), in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(isDarkMode ? "Switch to light mode" : "Switch to dark mode")
            }

            Spacer(minLength: 24)

            VStack(alignment: .trailing, spacing: 12) {
                Text(expression.isEmpty ? " " : expression)
                    .font(.system(size: 20, weight: .regular, design: .rounded))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity, alignment: .trailing)

                Text(display)
                    .font(.system(size: 64, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .accessibilityLabel("Display: \(display)")
            }
            .padding(.horizontal, 8)
            .padding(.bottom, 12)

            VStack(spacing: 12) {
                ForEach(rows.indices, id: \.self) { rowIndex in
                    HStack(spacing: 12) {
                        ForEach(rows[rowIndex], id: \.self) { key in
                            Button { tap(key) } label: {
                                Text(key)
                                    .font(.system(size: key.count > 2 ? 21 : 27, weight: .medium, design: .rounded))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 66)
                                    .background(color(for: key), in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                                    .foregroundStyle(foreground(for: key))
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(accessibilityName(for: key))
                        }
                    }
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground))
        .preferredColorScheme(isDarkMode ? .dark : .light)
    }

    private func tap(_ key: String) {
        if let number = Int(key) {
            if startsNewNumber || display == "0" {
                display = String(number)
                startsNewNumber = false
            } else if display.count < 14 {
                display += String(number)
            }
            return
        }

        switch key {
        case ".":
            if startsNewNumber { display = "0"; startsNewNumber = false }
            if !display.contains(".") { display += "." }
        case "AC":
            display = "0"; storedValue = nil; pendingOperation = nil
            expression = ""; startsNewNumber = true
        case "⌫":
            if !startsNewNumber {
                display = String(display.dropLast())
                if display.isEmpty || display == "-" { display = "0"; startsNewNumber = true }
            }
        case "±":
            if let value = currentValue { setDisplay(-value) }
        case "%":
            if let value = currentValue { setDisplay(value / 100) }
        case "1/x":
            if let value = currentValue {
                guard value != 0 else { showError(); return }
                setDisplay(1 / value)
            }
        case "+", "−", "×", "÷", "^":
            guard let value = currentValue else { return }
            storedValue = value; pendingOperation = key
            expression = "\(display) \(key)"; startsNewNumber = true
        case "=":
            calculate()
        default: break
        }
    }

    private var currentValue: Double? { Double(display) }

    private func calculate() {
        guard let lhs = storedValue, let rhs = currentValue, let operation = pendingOperation else { return }
        let result: Double
        switch operation {
        case "+": result = lhs + rhs
        case "−": result = lhs - rhs
        case "×": result = lhs * rhs
        case "÷":
            guard rhs != 0 else { showError(); return }
            result = lhs / rhs
        case "^": result = pow(lhs, rhs)
        default: return
        }
        guard result.isFinite else { showError(); return }
        expression = "\(format(lhs)) \(operation) \(format(rhs)) ="
        setDisplay(result)
        storedValue = nil; pendingOperation = nil; startsNewNumber = true
    }

    private func setDisplay(_ value: Double) {
        display = format(value)
        startsNewNumber = true
    }

    private func format(_ value: Double) -> String {
        if value == 0 { return "0" }
        if abs(value) >= 1e14 || abs(value) < 1e-8 {
            return String(format: "%.8g", value)
        }
        return String(format: "%.10g", value)
    }

    private func showError() {
        display = "Error"; storedValue = nil; pendingOperation = nil
        expression = ""; startsNewNumber = true
    }

    private func color(for key: String) -> Color {
        if ["÷", "×", "−", "+", "^", "="].contains(key) { return .red }
        if ["AC", "±", "%", "1/x", "⌫"].contains(key) { return Color(uiColor: .secondarySystemBackground) }
        return Color(uiColor: .tertiarySystemBackground)
    }

    private func foreground(for key: String) -> Color {
        if ["÷", "×", "−", "+", "^", "="].contains(key) { return .white }
        if ["AC", "±", "%", "1/x", "⌫"].contains(key) { return .primary }
        return .primary
    }

    private func accessibilityName(for key: String) -> String {
        switch key {
        case "÷": return "Divide"
        case "×": return "Multiply"
        case "−": return "Subtract"
        case "+": return "Add"
        case "^": return "Raise to a power"
        case "1/x": return "Reciprocal"
        case "⌫": return "Delete"
        default: return key
        }
    }
}
