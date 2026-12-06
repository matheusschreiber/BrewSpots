import SwiftUI
import UIKit

extension View {
    /// Shows a floating "hide keyboard" button above the keyboard, on the
    /// right, whenever the keyboard is open.
    func keyboardDismissButton() -> some View {
        modifier(KeyboardDismissButtonModifier())
    }
}

private struct KeyboardDismissButtonModifier: ViewModifier {
    @State private var isKeyboardVisible = false

    func body(content: Content) -> some View {
        content
            // With the keyboard open, the bottom of this overlay sits right
            // on top of the keyboard.
            .overlay(alignment: .bottomTrailing) {
                if isKeyboardVisible {
                    Button(action: hideKeyboard) {
                        Image(systemName: "keyboard.chevron.compact.down")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 46, height: 46)
                            .background(Brand.gradient, in: Circle())
                            .overlay(Circle().stroke(.white, lineWidth: 2))
                            .shadow(color: Brand.ink.opacity(0.25), radius: 8, x: 0, y: 4)
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 16)
                    .padding(.bottom, 10)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
                    .accessibilityLabel("Hide keyboard")
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in
                withAnimation(.spring(duration: 0.25)) { isKeyboardVisible = true }
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification)) { _ in
                withAnimation(.spring(duration: 0.2)) { isKeyboardVisible = false }
            }
    }

    private func hideKeyboard() {
        // Asks whichever text field is active to give up focus.
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
        )
    }
}
