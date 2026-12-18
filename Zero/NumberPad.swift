import SwiftUI

/// Custom numeric keypad (iOS 17+). Entry is ATM-style: digits push in from the right
/// as cents, so there's no decimal key. Typing 1 0 0 0 0 0 0 gives 10,000.00.
struct NumberPad: View {
    @Binding var cents: Int
    var onConfirm: () -> Void = {}

    private let maxCents = 999_999_999          // 9,999,999.99
    private let rows = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"]]

    var body: some View {
        VStack(spacing: 12) {
            ForEach(rows, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { digitKey($0) }
                }
            }
            HStack(spacing: 12) {
                Button(action: backspace) {
                    Image(systemName: "delete.left.fill")
                        .font(.system(size: 26))
                }
                .buttonStyle(PadKeyStyle())
                .accessibilityLabel("Delete")

                digitKey("0")

                Button(action: onConfirm) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 30, weight: .medium))
                }
                .buttonStyle(PadKeyStyle(fill: .primary, foreground: Color(.systemBackground)))
                .accessibilityLabel("Done")
            }
        }
        .padding(.horizontal, 20)
        .sensoryFeedback(.impact(weight: .light), trigger: cents)
    }

    private func digitKey(_ digit: String) -> some View {
        Button {
            let next = cents * 10 + Int(digit)!
            if next <= maxCents { cents = next }
        } label: {
            Text(digit).font(.system(size: 44, weight: .light, design: .rounded))
        }
        .buttonStyle(PadKeyStyle())
    }

    private func backspace() { cents /= 10 }
}

extension Color {
    /// Key colour: white in light mode, dark grey in dark mode.
    static let padKey = Color(UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(white: 0.22, alpha: 1) : .white
    })
}

/// Rounded key that follows light/dark mode and dims/shrinks slightly while pressed.
struct PadKeyStyle: ButtonStyle {
    var fill: Color = .padKey
    var foreground: Color = .primary

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: 72)
            .background(
                configuration.isPressed ? fill.opacity(0.6) : fill,
                in: RoundedRectangle(cornerRadius: 28, style: .continuous)
            )
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Example screen

struct AmountEntryDemo: View {
    @State private var cents = 1_000_000   // 10,000.00

    private var amountText: String {
        (Double(cents) / 100).formatted(.currency(code: "AUD"))
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text("Save").font(.system(size: 34, weight: .semibold))

                HStack(spacing: 10) {
                    Text(amountText)
                        .font(.system(size: 34, weight: .semibold).monospacedDigit())
                    Button { cents = 0 } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 26))
                            .foregroundStyle(.gray)
                    }
                    .accessibilityLabel("Clear amount")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Capsule().fill(Color.padKey))
                .overlay(Capsule().stroke(.gray.opacity(0.7), lineWidth: 2))
            }
            .padding(.horizontal, 20)
            .padding(.top, 40)

            Spacer()

            NumberPad(cents: $cents) {
                // handle confirm: save, dismiss, etc.
            }
            .padding(.bottom, 12)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
    }
}

#Preview { AmountEntryDemo() }
