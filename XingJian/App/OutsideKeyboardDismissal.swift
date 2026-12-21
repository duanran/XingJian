import SwiftUI
import UIKit

extension View {
    func dismissKeyboardOnOutsideTap(whileEditing: Bool, action: @escaping () -> Void) -> some View {
        background(OutsideKeyboardDismissal(whileEditing: whileEditing, action: action))
    }
}

private struct OutsideKeyboardDismissal: UIViewRepresentable {
    let whileEditing: Bool
    let action: () -> Void

    func makeUIView(context: Context) -> TapRegion {
        let region = TapRegion()
        region.isUserInteractionEnabled = false
        return region
    }

    func updateUIView(_ region: TapRegion, context: Context) {
        region.dismiss = whileEditing ? action : nil
    }

    static func dismantleUIView(_ region: TapRegion, coordinator: Void) {
        region.detach()
    }

    final class TapRegion: UIView, UIGestureRecognizerDelegate {
        var dismiss: (() -> Void)? {
            didSet { outsideTap.isEnabled = dismiss != nil }
        }

        private weak var registeredWindow: UIWindow?
        private lazy var outsideTap: UITapGestureRecognizer = {
            let gesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
            gesture.delegate = self
            gesture.cancelsTouchesInView = false
            gesture.isEnabled = false
            return gesture
        }()

        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard registeredWindow !== window else { return }
            detach()
            window?.addGestureRecognizer(outsideTap)
            registeredWindow = window
        }

        func detach() {
            registeredWindow?.removeGestureRecognizer(outsideTap)
            registeredWindow = nil
        }

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
            guard dismiss != nil, bounds.contains(touch.location(in: self)) else { return false }

            // Leave caret movement, text selection and editing menus to the native input.
            var ancestor = touch.view
            while let view = ancestor {
                if view is UITextField || view is UITextView { return false }
                ancestor = view.superview
            }
            return true
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            true
        }

        @objc private func dismissKeyboard() {
            dismiss?()
        }
    }
}
