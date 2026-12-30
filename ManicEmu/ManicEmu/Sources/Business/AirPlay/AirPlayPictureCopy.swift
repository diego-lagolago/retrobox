//
//  AirPlayPictureCopy.swift
//  ManicEmu
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import Metal
import MetalKit
import UIKit

/// Copy candidates for a running picture. Candidate 2 is the shipped present tap.
enum AirPlayPictureCopyCandidate: Int {
    case asImage = 1
    case metalLayer = 2
    case snapshotView = 3
}

/// Copies the play-scene picture once per display refresh. Does not call LibretroCore.snapshot.
final class AirPlayPictureCopy {
    weak var sourceView: UIView?
    var candidate: AirPlayPictureCopyCandidate = .metalLayer
    var onFrame: ((UIImage, TimeInterval) -> Void)?
    var onCopyAttempt: ((TimeInterval) -> Void)?

    private var displayLink: CADisplayLink?
    private var displayLinkProxy: DisplayLinkProxy?

    func start() {
        guard displayLink == nil else { return }
        let proxy = DisplayLinkProxy()
        proxy.owner = self
        displayLinkProxy = proxy
        let link = CADisplayLink(target: proxy, selector: #selector(DisplayLinkProxy.tick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
        displayLinkProxy = nil
    }

    deinit {
        stop()
    }

    fileprivate func tick() {
        let started = CACurrentMediaTime()
        let image = copyCurrentFrame()
        let duration = CACurrentMediaTime() - started
        guard let image else {
            onCopyAttempt?(duration)
            return
        }
        onFrame?(image, duration)
    }

    /// One capture of the visible game picture. Returns nil when the source has no size yet.
    func copyCurrentFrame() -> UIImage? {
        guard let sourceView, sourceView.bounds.width > 1, sourceView.bounds.height > 1 else { return nil }
        let surface = Self.drawingSurface(in: sourceView)
        guard surface.bounds.width > 1, surface.bounds.height > 1 else { return nil }
        switch candidate {
        case .asImage:
            return surface.asImage()
        case .metalLayer:
            return nil
        case .snapshotView:
            return copySnapshotView(from: surface)
        }
    }

    static func drawingSurface(in gameView: UIView) -> UIView {
        if let metalView = gameView as? MTKView {
            return metalView
        }
        if let nested = firstMetalView(in: gameView) {
            return nested
        }
        if gameView.layer is CAMetalLayer {
            return gameView
        }
        if let nestedLayerView = firstCAMetalLayerView(in: gameView) {
            return nestedLayerView
        }
        return gameView
    }

    private static func firstMetalView(in view: UIView) -> MTKView? {
        for child in view.subviews {
            if let metalView = child as? MTKView {
                return metalView
            }
            if let nested = firstMetalView(in: child) {
                return nested
            }
        }
        return nil
    }

    private static func firstCAMetalLayerView(in view: UIView) -> UIView? {
        for child in view.subviews {
            if child.layer is CAMetalLayer {
                return child
            }
            if let nested = firstCAMetalLayerView(in: child) {
                return nested
            }
        }
        return nil
    }

    private func copySnapshotView(from view: UIView) -> UIImage? {
        guard let snapshot = view.snapshotView(afterScreenUpdates: false) else { return nil }
        snapshot.frame = view.bounds
        snapshot.isHidden = true
        view.addSubview(snapshot)
        snapshot.layoutIfNeeded()
        let image = snapshot.asImage()
        snapshot.removeFromSuperview()
        return image
    }

}

/// Forwards CADisplayLink ticks without retaining the copy loop.
private final class DisplayLinkProxy: NSObject {
    weak var owner: AirPlayPictureCopy?

    @objc func tick(_ link: CADisplayLink) {
        owner?.tick()
    }
}
