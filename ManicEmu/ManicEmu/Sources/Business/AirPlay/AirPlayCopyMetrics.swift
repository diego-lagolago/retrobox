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
    private var successesInWindow = 0
    private var failuresInWindow = 0
    private var windowStarted = CACurrentMediaTime()
    private var lastSuccessDuration: TimeInterval = 0
    private var successesPerSecond: Double = 0
    private var failuresPerSecond: Double = 0
    private var lastLog = CACurrentMediaTime()
    private var tapClock: CADisplayLink?
    private var tapClockProxy: MetricsClockProxy?

    private override init() {
        super.init()
    }

    func start(on playView: UIView, session: AirPlayPictureSession) {
#if DEBUG
        self.session = session
        if overlay == nil {
            successesInWindow = 0
            failuresInWindow = 0
            windowStarted = CACurrentMediaTime()
            successesPerSecond = 0
            failuresPerSecond = 0
            lastSuccessDuration = 0
        }
        showOverlay(on: playView)
        refreshPath(session.currentPathNumber)
#endif
    }

    func stop() {
#if DEBUG
        stopTapClock()
        overlay?.removeFromSuperview()
        overlay = nil
        session = nil
#endif
    }

    func startTapClock() {
#if DEBUG
        guard tapClock == nil else { return }
        let proxy = MetricsClockProxy()
        proxy.owner = self
        tapClockProxy = proxy
        let link = CADisplayLink(target: proxy, selector: #selector(MetricsClockProxy.tick(_:)))
        link.add(to: .main, forMode: .common)
        tapClock = link
#endif
    }

    func stopTapClock() {
#if DEBUG
        tapClock?.invalidate()
        tapClock = nil
        tapClockProxy = nil
#endif
    }

    func recordSuccess(duration: TimeInterval) {
#if DEBUG
        lastSuccessDuration = duration
        successesInWindow += 1
        rollWindowIfNeeded()
        refreshPath(session?.currentPathNumber ?? 0)
        logIfNeeded()
#endif
    }

    func recordFailure() {
#if DEBUG
        failuresInWindow += 1
        rollWindowIfNeeded()
        refreshPath(session?.currentPathNumber ?? 0)
        logIfNeeded()
#endif
    }

    func refreshPath(_ path: Int) {
#if DEBUG
        overlay?.text = String(format: "%.0f  %.0f  %.1f  %d",
                               successesPerSecond,
                               failuresPerSecond,
                               lastSuccessDuration * 1000,
                               path)
#endif
    }

    fileprivate func clockTick() {
#if DEBUG
        rollWindowIfNeeded()
        refreshPath(session?.currentPathNumber ?? 0)
#endif
    }

#if DEBUG
    private func rollWindowIfNeeded() {
        let now = CACurrentMediaTime()
        let elapsed = now - windowStarted
        guard elapsed >= 1 else { return }
        successesPerSecond = Double(successesInWindow) / elapsed
        failuresPerSecond = Double(failuresInWindow) / elapsed
        successesInWindow = 0
        failuresInWindow = 0
        windowStarted = now
        if successesPerSecond == 0 {
            lastSuccessDuration = 0
        }
    }

    private func logIfNeeded() {
        let now = CACurrentMediaTime()
        guard now - lastLog >= 1 else { return }
        lastLog = now
        Log.debug("[AirPlayCopy] success/s \(String(format: "%.1f", successesPerSecond)) fail/s \(String(format: "%.1f", failuresPerSecond)) duration_ms \(String(format: "%.2f", lastSuccessDuration * 1000)) path \(session?.currentPathNumber ?? 0)")
    }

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
                label.widthAnchor.constraint(greaterThanOrEqualToConstant: 160)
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

/// Forwards the DEBUG metrics clock without retaining the metrics object.
private final class MetricsClockProxy: NSObject {
    weak var owner: AirPlayCopyMetrics?

    @objc func tick(_ link: CADisplayLink) {
        owner?.clockTick()
    }
}
