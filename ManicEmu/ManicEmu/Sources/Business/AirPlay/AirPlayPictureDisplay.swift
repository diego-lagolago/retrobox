//
//  AirPlayPictureDisplay.swift
//  ManicEmu
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import MetalKit
import UIKit

/// Citra fullscreen path. Secondary layer is the shipped default.
enum AirPlayCitraPicturePath: Int {
    case secondaryLayer = 4
    case windowCopy = 5
}

/// Owns the TV copy session. `gameMetalView` stays in the play scene.
final class AirPlayPictureSession {
    static let shared = AirPlayPictureSession()

    private let copy = AirPlayPictureCopy()
    private let imageView = UIImageView()
    private var textureView: AirPlayMetalTextureView?
    private var citraMetalView: MTKView?
    private weak var airPlayViewController: AirPlayViewController?
    private weak var playView: UIView?
    private weak var citraBridge: ThreeDSEmulatorBridge?
    private var isCitra = false
    private var citraPath: AirPlayCitraPicturePath = .secondaryLayer
    private var running = false
    private var usingMetalTap = false
    private var sessionFallbackToPath1 = false

    private init() {
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .black
        imageView.clipsToBounds = true
        copy.candidate = .metalLayer
        copy.onFrame = { [weak self] image, duration in
            self?.imageView.image = image
            AirPlayCopyMetrics.shared.recordSuccess(duration: duration)
        }
        copy.onCopyAttempt = { _ in
            AirPlayCopyMetrics.shared.recordFailure()
        }
        let tap = AirPlayMetalFrameTap.shared
        tap.onBlitSuccess = { [weak self] duration in
            self?.handleTapSuccess(duration: duration)
        }
        tap.onBlitFailure = { [weak self] in
            self?.handleTapFailure()
        }
        tap.onNeedFallback = { [weak self] in
            self?.fallbackMetalTapToPath1()
        }
    }

    func start(sourceView: UIView,
               playView: UIView,
               airPlayViewController: AirPlayViewController,
               isCitra: Bool,
               citraBridge: ThreeDSEmulatorBridge?) {
        let sameSource = copy.sourceView === sourceView
        self.airPlayViewController = airPlayViewController
        self.playView = playView
        self.citraBridge = citraBridge
        self.isCitra = isCitra
        copy.sourceView = sourceView
        if running, sameSource {
            applyCurrentPath()
            AirPlayCopyMetrics.shared.start(on: playView, session: self)
            return
        }
        running = true
        sessionFallbackToPath1 = false
        applyCurrentPath()
        AirPlayCopyMetrics.shared.start(on: playView, session: self)
    }

    func stop() {
        running = false
        stopMetalTap()
        copy.stop()
        imageView.image = nil
        imageView.removeFromSuperview()
        textureView?.removeFromSuperview()
        citraMetalView?.removeFromSuperview()
        airPlayViewController?.removePictureCopyView()
        AirPlayCopyMetrics.shared.stop()
        airPlayViewController = nil
        playView = nil
        citraBridge = nil
        copy.sourceView = nil
        copy.candidate = .metalLayer
        citraPath = .secondaryLayer
        sessionFallbackToPath1 = false
    }

    var currentPathNumber: Int {
        if isCitra {
            return citraPath.rawValue
        }
        return copy.candidate.rawValue
    }

    func cycleDebugPath() {
#if DEBUG
        if isCitra {
            citraPath = (citraPath == .secondaryLayer) ? .windowCopy : .secondaryLayer
        } else {
            switch copy.candidate {
            case .metalLayer:
                copy.candidate = .asImage
            case .asImage:
                copy.candidate = .snapshotView
            case .snapshotView:
                copy.candidate = .metalLayer
            }
            sessionFallbackToPath1 = false
        }
        if running {
            applyCurrentPath()
        }
        AirPlayCopyMetrics.shared.refreshPath(currentPathNumber)
        Log.debug("[AirPlayCopy] path \(currentPathNumber)")
#endif
    }

    private func applyCurrentPath() {
        guard let airPlayViewController else { return }
        if isCitra, citraPath == .secondaryLayer, startCitraSecondaryLayer(on: airPlayViewController) {
            stopMetalTap()
            copy.stop()
            imageView.removeFromSuperview()
            textureView?.removeFromSuperview()
            return
        }
        if isCitra {
            citraPath = .windowCopy
            copy.candidate = .asImage
            startWindowCopy(on: airPlayViewController)
            return
        }
        if copy.candidate == .metalLayer, !sessionFallbackToPath1, startMetalTapIfPossible(on: airPlayViewController) {
            return
        }
        if copy.candidate == .metalLayer {
            sessionFallbackToPath1 = true
            copy.candidate = .asImage
        }
        startWindowCopy(on: airPlayViewController)
    }

    private func startMetalTapIfPossible(on airPlayViewController: AirPlayViewController) -> Bool {
        guard let sourceView = copy.sourceView else { return false }
        let surface = AirPlayPictureCopy.drawingSurface(in: sourceView)
        guard surface.bounds.width > 1, surface.bounds.height > 1 else { return false }
        guard let metalLayer = surface.layer as? CAMetalLayer else { return false }
        let tap = AirPlayMetalFrameTap.shared
        if usingMetalTap, tap.isArmed {
            showTextureView(on: airPlayViewController, device: metalLayer.device)
            return true
        }
        stopMetalTap()
        copy.stop()
        imageView.removeFromSuperview()
        guard tap.arm(layer: metalLayer, metalView: surface as? MTKView) else {
            sessionFallbackToPath1 = true
            return false
        }
        usingMetalTap = true
        showTextureView(on: airPlayViewController, device: metalLayer.device)
        AirPlayCopyMetrics.shared.startTapClock()
        return true
    }

    private func showTextureView(on airPlayViewController: AirPlayViewController, device: MTLDevice?) {
        let view = textureView ?? AirPlayMetalTextureView(frame: .zero, device: device ?? MTLCreateSystemDefaultDevice())
        if view.device == nil {
            view.device = device ?? MTLCreateSystemDefaultDevice()
        }
        textureView = view
        airPlayViewController.addPictureCopyView(view)
    }

    private func handleTapSuccess(duration: TimeInterval) {
        guard usingMetalTap else { return }
        textureView?.show(AirPlayMetalFrameTap.shared.latestTexture)
        AirPlayCopyMetrics.shared.recordSuccess(duration: duration)
    }

    private func handleTapFailure() {
        guard usingMetalTap else { return }
        AirPlayCopyMetrics.shared.recordFailure()
    }

    private func fallbackMetalTapToPath1() {
        guard running, usingMetalTap else { return }
        sessionFallbackToPath1 = true
        stopMetalTap()
        copy.candidate = .asImage
        applyCurrentPath()
        AirPlayCopyMetrics.shared.refreshPath(currentPathNumber)
    }

    private func stopMetalTap() {
        usingMetalTap = false
        AirPlayMetalFrameTap.shared.disarm()
        textureView?.show(nil)
        textureView?.removeFromSuperview()
        AirPlayCopyMetrics.shared.stopTapClock()
    }

    private func startWindowCopy(on airPlayViewController: AirPlayViewController) {
        stopMetalTap()
        citraMetalView?.removeFromSuperview()
        airPlayViewController.addPictureCopyView(imageView)
        copy.start()
    }

    private func startCitraSecondaryLayer(on airPlayViewController: AirPlayViewController) -> Bool {
#if !SIMULATOR && !os(tvOS)
        guard let citraBridge else { return false }
        let metalView = citraMetalView ?? MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())
        citraMetalView = metalView
        airPlayViewController.addPictureCopyView(metalView)
        metalView.layoutIfNeeded()
        airPlayViewController.view.layoutIfNeeded()
        var size = metalView.bounds.size
        if size.width < 1 || size.height < 1, let window = ExternalSceneDelegate.externalWindow {
            size = window.bounds.size
        }
        // A size below 1 counts as a failed secondary-layer allocation.
        if size.width < 1 || size.height < 1 {
            return false
        }
        guard citraBridge.allocateSecondaryAirPlayLayer(for: metalView, size: size) else {
            metalView.removeFromSuperview()
            return false
        }
        citraBridge.refreshSecondaryAirPlayOrientation()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { [weak self] in
            self?.citraBridge?.refreshSecondaryAirPlayOrientation()
        }
        return true
#else
        return false
#endif
    }
}
