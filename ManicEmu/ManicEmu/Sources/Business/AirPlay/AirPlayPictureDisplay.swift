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
    private var citraMetalView: MTKView?
    private weak var airPlayViewController: AirPlayViewController?
    private weak var playView: UIView?
    private weak var citraBridge: ThreeDSEmulatorBridge?
    private var isCitra = false
    private var citraPath: AirPlayCitraPicturePath = .secondaryLayer
    private var running = false

    private init() {
        imageView.contentMode = .scaleAspectFit
        imageView.backgroundColor = .black
        imageView.clipsToBounds = true
        copy.onFrame = { [weak self] image, _ in
            self?.imageView.image = image
        }
        copy.onCopyAttempt = { duration in
            AirPlayCopyMetrics.shared.recordCopy(duration: duration)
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
        applyCurrentPath()
        AirPlayCopyMetrics.shared.start(on: playView, session: self)
    }

    func stop() {
        running = false
        copy.stop()
        imageView.image = nil
        imageView.removeFromSuperview()
        citraMetalView?.removeFromSuperview()
        airPlayViewController?.removePictureCopyView()
        AirPlayCopyMetrics.shared.stop()
        airPlayViewController = nil
        playView = nil
        citraBridge = nil
        copy.sourceView = nil
        copy.candidate = .asImage
        citraPath = .secondaryLayer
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
            case .asImage:
                copy.candidate = .metalLayer
            case .metalLayer:
                copy.candidate = .snapshotView
            case .snapshotView:
                copy.candidate = .asImage
            }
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
            copy.stop()
            imageView.removeFromSuperview()
            return
        }
        if isCitra {
            citraPath = .windowCopy
        }
        startWindowCopy(on: airPlayViewController)
    }

    private func startWindowCopy(on airPlayViewController: AirPlayViewController) {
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
        // Size can still be zero on the first layout pass. Keep the secondary view and retry later.
        if size.width < 1 || size.height < 1 {
            return true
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
