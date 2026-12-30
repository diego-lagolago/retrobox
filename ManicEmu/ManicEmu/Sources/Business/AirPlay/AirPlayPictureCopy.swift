//
//  AirPlayPictureCopy.swift
//  ManicEmu
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import Metal
import MetalKit
import UIKit

/// Copy candidates for a running picture. Candidate 1 is the shipped default.
enum AirPlayPictureCopyCandidate: Int {
    case asImage = 1
    case metalLayer = 2
    case snapshotView = 3
}

/// Copies the play-scene picture once per display refresh. Does not call LibretroCore.snapshot.
final class AirPlayPictureCopy {
    weak var sourceView: UIView?
    var candidate: AirPlayPictureCopyCandidate = .asImage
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
        onCopyAttempt?(duration)
        guard let image else { return }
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
            return copyMetalLayer(from: surface) ?? copyMetalLayer(from: sourceView)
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

    /// Reads CAMetalLayer contents or a CPU-readable drawable texture when the app can get them without a Libretro change.
    private func copyMetalLayer(from view: UIView) -> UIImage? {
        let layer = view.layer
        if let image = imageFromLayerContents(layer.contents) {
            return image
        }
        guard let metalLayer = layer as? CAMetalLayer else { return nil }
        if let image = imageFromLayerContents(metalLayer.contents) {
            return image
        }
        guard let metalView = view as? MTKView,
              let texture = metalView.currentDrawable?.texture else { return nil }
        return imageFromTexture(texture)
    }

    private func imageFromLayerContents(_ contents: Any?) -> UIImage? {
        guard let contents else { return nil }
        let object = contents as AnyObject
        guard CFGetTypeID(object) == CGImage.typeID else { return nil }
        return UIImage(cgImage: object as! CGImage)
    }

    private func imageFromTexture(_ texture: MTLTexture) -> UIImage? {
        guard texture.storageMode != .private else { return nil }
        let width = texture.width
        let height = texture.height
        guard width > 0, height > 0 else { return nil }
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var bytes = [UInt8](repeating: 0, count: height * bytesPerRow)
        texture.getBytes(&bytes,
                         bytesPerRow: bytesPerRow,
                         from: MTLRegionMake2D(0, 0, width, height),
                         mipmapLevel: 0)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo.byteOrder32Little.union(CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedFirst.rawValue))
        guard let provider = CGDataProvider(data: Data(bytes) as CFData),
              let cgImage = CGImage(width: width,
                                    height: height,
                                    bitsPerComponent: 8,
                                    bitsPerPixel: 32,
                                    bytesPerRow: bytesPerRow,
                                    space: colorSpace,
                                    bitmapInfo: bitmapInfo,
                                    provider: provider,
                                    decode: nil,
                                    shouldInterpolate: false,
                                    intent: .defaultIntent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

/// Forwards CADisplayLink ticks without retaining the copy loop.
private final class DisplayLinkProxy: NSObject {
    weak var owner: AirPlayPictureCopy?

    @objc func tick(_ link: CADisplayLink) {
        owner?.tick()
    }
}
