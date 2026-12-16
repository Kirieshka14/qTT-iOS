import UIKit
import SwiftUI

@objc(QTTSettingsHost)
public final class QTTSettingsHost: NSObject {

    private static var mascotWindowOverlayTag = 0x5154544D

    @objc public static func presentSettings(from presenter: UIViewController?) {
        DispatchQueue.main.async {
            guard let topVC = presenter ?? findTopViewController() else { return }
            let root = QTTSettingsRootView(onClose: { [weak topVC] in
                topVC?.dismiss(animated: true)
            })
            let host = UIHostingController(rootView: root)
            host.modalPresentationStyle = .fullScreen
            topVC.present(host, animated: true)
        }
    }

    @objc public static func attachMascotOverlayIfNeeded(to window: UIWindow?) {
        DispatchQueue.main.async {
            guard let win = window ?? activeKeyWindow() else { return }
            let enabled = QTTPrefs.shared().bool(forKey: "mascots_enabled", defaultValue: false)
            if let existing = win.viewWithTag(mascotWindowOverlayTag) {
                if !enabled {
                    existing.removeFromSuperview()
                }
                return
            }
            guard enabled else { return }
            let host = UIHostingController(rootView: JumpingMascotOverlayView())
            host.view.backgroundColor = .clear
            host.view.isUserInteractionEnabled = false
            host.view.tag = mascotWindowOverlayTag
            host.view.frame = win.bounds
            host.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            win.addSubview(host.view)
        }
    }

    @objc public static func showToast(_ message: String) {
        DispatchQueue.main.async {
            guard let win = activeKeyWindow() else { return }
            let label = UILabel()
            label.text = message
            label.textColor = .white
            label.font = .systemFont(ofSize: 13.5, weight: .semibold)
            label.textAlignment = .center
            label.numberOfLines = 2
            label.backgroundColor = UIColor(white: 0.08, alpha: 0.90)
            label.layer.cornerRadius = 18
            label.layer.masksToBounds = true
            label.alpha = 0

            let maxW = win.bounds.width - 48
            let size = label.sizeThatFits(CGSize(width: maxW - 32, height: 80))
            let w = min(maxW, size.width + 32)
            let h = max(38, size.height + 16)
            label.frame = CGRect(
                x: (win.bounds.width - w) / 2,
                y: win.safeAreaInsets.top + 14,
                width: w,
                height: h
            )
            win.addSubview(label)
            UIView.animate(withDuration: 0.22) {
                label.alpha = 1
            } completion: { _ in
                UIView.animate(withDuration: 0.25, delay: 2.0, options: []) {
                    label.alpha = 0
                } completion: { _ in
                    label.removeFromSuperview()
                }
            }
        }
    }

    private static func activeKeyWindow() -> UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }
    }

    private static func findTopViewController() -> UIViewController? {
        guard var top = activeKeyWindow()?.rootViewController else { return nil }
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }
}
