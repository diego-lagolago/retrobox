//
//  AirPlayCopyMetrics.swift
//  ManicEmu
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import UIKit

/// DEBUG-only copy counters and path switch. Release and Sideload keep the shipped path.
final class AirPlayCopyMetrics: NSObject {
    static let shared = AirPlayCopyMetrics()

    private weak var session: AirPlayPictureSession?
    private var overlay: UILabel?
    private var copiesInWindow = 0
    private var windowStarted = CACurrentMediaTime()
    private var lastDuration: TimeInterval = 0
    private var copiesPerSecond: Double = 0
    private var lastLog = CACurrentMediaTime()

    private override init() {
        super.init()
    }

    func start(on playView: UIView, session: AirPlayPictureSession) {
#if DEBUG
        self.session = session
        if overlay == nil {
            copiesInWindow = 0
            windowStarted = CACurrentMediaTime()
            copiesPerSecond = 0
            lastDuration = 0
        }
        showOverlay(on: playView)
        refreshPath(session.currentPathNumber)
#endif
    }

    func stop() {
#if DEBUG
        overlay?.removeFromSuperview()
        overlay = nil
        session = nil
#endif
    }

    func recordCopy(duration: TimeInterval) {
#if DEBUG
        lastDuration = duration
        copiesInWindow += 1
        let now = CACurrentMediaTime()
        let elapsed = now - windowStarted
        if elapsed >= 1 {
            copiesPerSecond = Double(copiesInWindow) / elapsed
            copiesInWindow = 0
            windowStarted = now
        }
        refreshPath(session?.currentPathNumber ?? 0)
        if now - lastLog >= 1 {
            lastLog = now
            Log.debug("[AirPlayCopy] copies/s \(String(format: "%.1f", copiesPerSecond)) duration_ms \(String(format: "%.2f", lastDuration * 1000)) path \(session?.currentPathNumber ?? 0)")
        }
#endif
    }

    func refreshPath(_ path: Int) {
#if DEBUG
        overlay?.text = String(format: "%.0f  %.1f  %d", copiesPerSecond, lastDuration * 1000, path)
#endif
    }

#if DEBUG
    private func showOverlay(on playView: UIView) {
        let label = overlay ?? UILabel()
        label.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        label.textColor = .white
        label.backgroundColor = UIColor.black.withAlphaComponent(0.55)
        label.textAlignment = .center
        label.isUserInteractionEnabled = true
        label.translatesAutoresizingMaskIntoConstraints = false
        if label.superview !== playView {
            label.removeFromSuperview()
            playView.addSubview(label)
            NSLayoutConstraint.activate([
                label.leadingAnchor.constraint(equalTo: playView.safeAreaLayoutGuide.leadingAnchor, constant: 8),
                label.topAnchor.constraint(equalTo: playView.safeAreaLayoutGuide.topAnchor, constant: 8),
                label.heightAnchor.constraint(equalToConstant: 22),
                label.widthAnchor.constraint(greaterThanOrEqualToConstant: 120)
            ])
        }
        if label.gestureRecognizers?.isEmpty ?? true {
            label.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(handleTap)))
        }
        overlay = label
        playView.bringSubviewToFront(label)
    }

    @objc private func handleTap() {
        session?.cycleDebugPath()
    }
#endif
}
