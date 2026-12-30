//
//  AirPlayMetalFrameTap.swift
//  ManicEmu
//
// SPDX-License-Identifier: AGPL-3.0-or-later

import Metal
import MetalKit
import ObjectiveC
import QuartzCore
import UIKit

/// Process-wide present tap for the play-scene CAMetalLayer. The game keeps its own nextDrawable.
final class AirPlayMetalFrameTap {
    static let shared = AirPlayMetalFrameTap()

    var onBlitSuccess: ((TimeInterval) -> Void)?
    var onBlitFailure: (() -> Void)?
    var onNeedFallback: (() -> Void)?

    private let lock = NSLock()
    private var hooksInstalled = false
    private var presentHookReady = false
    private var armed = false
    private weak var gameLayer: CAMetalLayer?
    private var savedLayerFramebufferOnly: Bool?
    private var savedViewFramebufferOnly: Bool?
    private var framebufferLayer: CAMetalLayer?
    private var framebufferView: MTKView?
    private var drawableIDs = Set<ObjectIdentifier>()
    private var copiedDrawableIDs = Set<ObjectIdentifier>()
    private var destinationTextures: [MTLTexture] = []
    private var writeIndex = 0
    private var publishedTexture: MTLTexture?
    private var displayedTextureHolds: [ObjectIdentifier: Int] = [:]
    private var inFlightWrites = Set<ObjectIdentifier>()
    private var copyQueue: MTLCommandQueue?
    private var seenFirstGamePresent = false
    private var presentsAfterFirst = 0
    private var hadSuccessfulBlit = false
    private var fallbackPosted = false
    private var generation = 0
    private let fallbackPresentLimit = 30

    private init() {}

    var latestTexture: MTLTexture? {
        lock.lock()
        defer { lock.unlock() }
        return publishedTexture
    }

    var isArmed: Bool {
        lock.lock()
        defer { lock.unlock() }
        return armed
    }

    /// Installs present hooks once. Returns false when no present selector can be replaced.
    @discardableResult
    func installHooksIfNeeded() -> Bool {
        lock.lock()
        if hooksInstalled {
            let ready = presentHookReady
            lock.unlock()
            return ready
        }
        lock.unlock()

        installNextDrawableHook()
        let commandHooked = installCommandBufferPresentHooks()
        lock.lock()
        hooksInstalled = true
        if commandHooked {
            presentHookReady = true
        }
        let ready = presentHookReady
        lock.unlock()
        return ready
    }

    /// Arms the tap for one play-scene layer. Repeated calls with the same layer stay armed.
    @discardableResult
    func arm(layer: CAMetalLayer, metalView: MTKView?) -> Bool {
        lock.lock()
        let alreadyArmed = armed && gameLayer === layer
        lock.unlock()
        if alreadyArmed {
            return true
        }
        disarm()
        applyFramebufferOnly(layer: layer, metalView: metalView)
        installHooksIfNeeded()
        if let device = layer.device {
            _ = installCommandBufferPresentHooks(device: device)
        }
        lock.lock()
        generation += 1
        gameLayer = layer
        drawableIDs.removeAll()
        copiedDrawableIDs.removeAll()
        destinationTextures.removeAll()
        writeIndex = 0
        publishedTexture = nil
        displayedTextureHolds.removeAll()
        inFlightWrites.removeAll()
        seenFirstGamePresent = false
        presentsAfterFirst = 0
        hadSuccessfulBlit = false
        fallbackPosted = false
        armed = true
        let commandReady = presentHookReady
        let canWaitForDrawable = originalNextDrawableIMP != nil
        if copyQueue == nil || copyQueue?.device !== layer.device {
            copyQueue = layer.device?.makeCommandQueue()
        }
        lock.unlock()
        if !commandReady && !canWaitForDrawable {
            disarm()
            return false
        }
        return true
    }

    func disarm() {
        lock.lock()
        armed = false
        gameLayer = nil
        drawableIDs.removeAll()
        copiedDrawableIDs.removeAll()
        destinationTextures.removeAll()
        writeIndex = 0
        publishedTexture = nil
        displayedTextureHolds.removeAll()
        inFlightWrites.removeAll()
        seenFirstGamePresent = false
        presentsAfterFirst = 0
        hadSuccessfulBlit = false
        fallbackPosted = false
        generation += 1
        lock.unlock()
        restoreFramebufferOnly()
    }

    fileprivate func noteNextDrawable(layer: AnyObject, drawable: AnyObject?) {
        guard let drawable else { return }
        lock.lock()
        guard armed, let gameLayer, layer === gameLayer else {
            lock.unlock()
            return
        }
        drawableIDs.insert(ObjectIdentifier(drawable))
        installDrawablePresentHooksIfNeededLocked(drawable: drawable)
        let commandOrDrawableReady = presentHookReady
        lock.unlock()
        if !commandOrDrawableReady {
            requestFallback()
        }
    }

    fileprivate func handleCommandBufferPresent(commandBuffer: AnyObject, drawable: AnyObject) {
        blitIfGameDrawable(drawable: drawable, commandBuffer: commandBuffer as? MTLCommandBuffer)
    }

    /// Returns true when the original drawable present was deferred until the own copy blit completes.
    fileprivate func handleDrawablePresent(drawable: AnyObject, presentOriginal: @escaping () -> Void) -> Bool {
        lock.lock()
        let alreadyCopied = copiedDrawableIDs.contains(ObjectIdentifier(drawable))
        lock.unlock()
        if alreadyCopied {
            return false
        }
        return blitIfGameDrawable(drawable: drawable, commandBuffer: nil, presentAfterOwnBlit: presentOriginal)
    }

    fileprivate func forgetDrawable(_ drawable: AnyObject) {
        let identifier = ObjectIdentifier(drawable)
        lock.lock()
        drawableIDs.remove(identifier)
        copiedDrawableIDs.remove(identifier)
        lock.unlock()
    }

    @discardableResult
    private func blitIfGameDrawable(drawable: AnyObject, commandBuffer: MTLCommandBuffer?, presentAfterOwnBlit: (() -> Void)? = nil) -> Bool {
        lock.lock()
        let armedNow = armed
        let gameLayer = self.gameLayer
        let knownIDs = drawableIDs
        lock.unlock()
        guard armedNow, let gameLayer else { return false }

        guard let mappedLayer = layer(for: drawable, knownIDs: knownIDs) else { return false }
        guard mappedLayer === gameLayer else { return false }

        noteGamePresent()
        let started = CACurrentMediaTime()
        guard let metalDrawable = drawable as? CAMetalDrawable else {
            reportFailure()
            return false
        }
        let source = metalDrawable.texture
        guard let destination = destinationTexture(matching: source) else {
            reportFailure()
            return false
        }
        if isTextureHeldByDisplay(destination) || isWriteInFlight(destination) {
            reportFailure()
            return false
        }

        let encoded: Bool
        if let commandBuffer {
            encoded = encodeBlit(from: source, to: destination, on: commandBuffer, started: started)
            if encoded {
                lock.lock()
                copiedDrawableIDs.insert(ObjectIdentifier(drawable))
                lock.unlock()
            }
        } else {
            encoded = encodeBlitOnOwnQueue(from: source, to: destination, started: started, presentAfterBlit: presentAfterOwnBlit)
        }
        guard encoded else {
            reportFailure()
            return false
        }
        if commandBuffer == nil {
            lock.lock()
            copiedDrawableIDs.insert(ObjectIdentifier(drawable))
            lock.unlock()
        }
        lock.lock()
        hadSuccessfulBlit = true
        lock.unlock()
        return commandBuffer == nil && presentAfterOwnBlit != nil
    }

    private func layer(for drawable: AnyObject, knownIDs: Set<ObjectIdentifier>) -> CAMetalLayer? {
        if let metalDrawable = drawable as? CAMetalDrawable {
            return metalDrawable.layer
        }
        if knownIDs.contains(ObjectIdentifier(drawable)) {
            lock.lock()
            let gameLayer = self.gameLayer
            lock.unlock()
            return gameLayer
        }
        return nil
    }

    private func destinationTexture(matching source: MTLTexture) -> MTLTexture? {
        lock.lock()
        if destinationTextures.count == 2,
           destinationTextures[0].device === source.device,
           destinationTextures[0].width == source.width,
           destinationTextures[0].height == source.height,
           destinationTextures[0].pixelFormat == source.pixelFormat,
           destinationTextures[1].device === source.device,
           destinationTextures[1].width == source.width,
           destinationTextures[1].height == source.height,
           destinationTextures[1].pixelFormat == source.pixelFormat {
            let texture = destinationTextures[writeIndex]
            lock.unlock()
            return texture
        }
        lock.unlock()

        let descriptor = MTLTextureDescriptor.texture2DDescriptor(pixelFormat: source.pixelFormat,
                                                                width: source.width,
                                                                height: source.height,
                                                                mipmapped: false)
        descriptor.usage = [.shaderRead, .shaderWrite]
        descriptor.storageMode = .private
        guard let first = source.device.makeTexture(descriptor: descriptor),
              let second = source.device.makeTexture(descriptor: descriptor) else { return nil }
        lock.lock()
        destinationTextures = [first, second]
        writeIndex = 0
        publishedTexture = nil
        let texture = destinationTextures[writeIndex]
        lock.unlock()
        return texture
    }

    private func encodeBlit(from source: MTLTexture, to destination: MTLTexture, on commandBuffer: MTLCommandBuffer, started: TimeInterval) -> Bool {
        guard source.width == destination.width, source.height == destination.height else { return false }
        guard let encoder = commandBuffer.makeBlitCommandEncoder() else { return false }
        encoder.copy(from: source,
                     sourceSlice: 0,
                     sourceLevel: 0,
                     sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                     sourceSize: MTLSize(width: source.width, height: source.height, depth: 1),
                     to: destination,
                     destinationSlice: 0,
                     destinationLevel: 0,
                     destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0))
        encoder.endEncoding()
        markWriteInFlight(destination)
        let tapGeneration = currentGeneration()
        let writtenTexture = destination
        commandBuffer.addCompletedHandler { [weak self] _ in
            guard let self else { return }
            self.clearWriteInFlight(writtenTexture)
            guard self.publishTextureIfCurrent(tapGeneration) else { return }
            self.publishCompletedWrite(writtenTexture)
            let duration = CACurrentMediaTime() - started
            let report = self.onBlitSuccess
            DispatchQueue.main.async {
                report?(duration)
            }
        }
        return true
    }

    private func publishCompletedWrite(_ texture: MTLTexture) {
        lock.lock()
        publishedTexture = texture
        writeIndex = writeIndex == 0 ? 1 : 0
        lock.unlock()
    }

    fileprivate func holdDisplayedTexture(_ texture: MTLTexture) {
        let identifier = ObjectIdentifier(texture)
        lock.lock()
        displayedTextureHolds[identifier, default: 0] += 1
        lock.unlock()
    }

    fileprivate func releaseDisplayedTexture(_ texture: MTLTexture) {
        let identifier = ObjectIdentifier(texture)
        lock.lock()
        if let count = displayedTextureHolds[identifier] {
            if count <= 1 {
                displayedTextureHolds.removeValue(forKey: identifier)
            } else {
                displayedTextureHolds[identifier] = count - 1
            }
        }
        lock.unlock()
    }

    private func isTextureHeldByDisplay(_ texture: MTLTexture) -> Bool {
        lock.lock()
        let held = displayedTextureHolds[ObjectIdentifier(texture)] != nil
        lock.unlock()
        return held
    }

    private func markWriteInFlight(_ texture: MTLTexture) {
        lock.lock()
        inFlightWrites.insert(ObjectIdentifier(texture))
        lock.unlock()
    }

    private func clearWriteInFlight(_ texture: MTLTexture) {
        lock.lock()
        inFlightWrites.remove(ObjectIdentifier(texture))
        lock.unlock()
    }

    private func isWriteInFlight(_ texture: MTLTexture) -> Bool {
        lock.lock()
        let inFlight = inFlightWrites.contains(ObjectIdentifier(texture))
        lock.unlock()
        return inFlight
    }

    private func encodeBlitOnOwnQueue(from source: MTLTexture, to destination: MTLTexture, started: TimeInterval, presentAfterBlit: (() -> Void)?) -> Bool {
        lock.lock()
        let queue = copyQueue ?? source.device.makeCommandQueue()
        copyQueue = queue
        lock.unlock()
        guard let queue, let commandBuffer = queue.makeCommandBuffer() else { return false }
        guard encodeBlit(from: source, to: destination, on: commandBuffer, started: started) else { return false }
        if let presentAfterBlit {
            commandBuffer.addCompletedHandler { _ in
                presentAfterBlit()
            }
        }
        commandBuffer.commit()
        return true
    }

    private func currentGeneration() -> Int {
        lock.lock()
        defer { lock.unlock() }
        return generation
    }

    @discardableResult
    private func publishTextureIfCurrent(_ tapGeneration: Int) -> Bool {
        lock.lock()
        let stillCurrent = armed && generation == tapGeneration
        lock.unlock()
        return stillCurrent
    }

    private func noteGamePresent() {
        lock.lock()
        if !seenFirstGamePresent {
            seenFirstGamePresent = true
            lock.unlock()
            return
        }
        presentsAfterFirst += 1
        let shouldFallback = !hadSuccessfulBlit && presentsAfterFirst >= fallbackPresentLimit && !fallbackPosted
        if shouldFallback {
            fallbackPosted = true
        }
        lock.unlock()
        if shouldFallback {
            let fallback = onNeedFallback
            DispatchQueue.main.async {
                fallback?()
            }
        }
    }

    private func reportFailure() {
        let report = onBlitFailure
        DispatchQueue.main.async {
            report?()
        }
    }

    private func applyFramebufferOnly(layer: CAMetalLayer, metalView: MTKView?) {
        lock.lock()
        let alreadySaved = savedLayerFramebufferOnly != nil
        lock.unlock()
        if alreadySaved { return }
        framebufferLayer = layer
        framebufferView = metalView
        savedLayerFramebufferOnly = layer.framebufferOnly
        layer.framebufferOnly = false
        if let metalView {
            savedViewFramebufferOnly = metalView.framebufferOnly
            metalView.framebufferOnly = false
        }
    }

    private func restoreFramebufferOnly() {
        if let savedLayerFramebufferOnly, let framebufferLayer {
            framebufferLayer.framebufferOnly = savedLayerFramebufferOnly
        }
        if let savedViewFramebufferOnly, let framebufferView {
            framebufferView.framebufferOnly = savedViewFramebufferOnly
        }
        savedLayerFramebufferOnly = nil
        savedViewFramebufferOnly = nil
        framebufferLayer = nil
        framebufferView = nil
    }

    private func requestFallback() {
        lock.lock()
        let shouldFallback = armed && !fallbackPosted
        if shouldFallback {
            fallbackPosted = true
        }
        lock.unlock()
        guard shouldFallback else { return }
        let fallback = onNeedFallback
        DispatchQueue.main.async {
            fallback?()
        }
    }

    private func installNextDrawableHook() {
        let selector = NSSelectorFromString("nextDrawable")
        guard let method = class_getInstanceMethod(CAMetalLayer.self, selector) else { return }
        originalNextDrawableIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject) -> AnyObject? = { layer in
            guard let original = originalNextDrawableIMP else { return nil }
            let call = unsafeBitCast(original, to: NextDrawableFn.self)
            let drawable = call(layer, selector)
            AirPlayMetalFrameTap.shared.noteNextDrawable(layer: layer, drawable: drawable)
            return drawable
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
    }

    private func installCommandBufferPresentHooks() -> Bool {
        guard let device = MTLCreateSystemDefaultDevice() else { return false }
        return installCommandBufferPresentHooks(device: device)
    }

    @discardableResult
    private func installCommandBufferPresentHooks(device: MTLDevice) -> Bool {
        lock.lock()
        if originalPresentDrawableIMP != nil || originalPresentDrawableAtTimeIMP != nil || originalPresentDrawableAfterIMP != nil {
            presentHookReady = true
            lock.unlock()
            return true
        }
        lock.unlock()
        guard let queue = device.makeCommandQueue(),
              let commandBuffer = queue.makeCommandBuffer(),
              let cls = object_getClass(commandBuffer) else { return false }
        var hooked = false
        hooked = hookCommandPresent(on: cls) || hooked
        hooked = hookCommandPresentAtTime(on: cls) || hooked
        hooked = hookCommandPresentAfterMinimumDuration(on: cls) || hooked
        if hooked {
            lock.lock()
            presentHookReady = true
            lock.unlock()
        }
        return hooked
    }

    private func hookCommandPresent(on cls: AnyClass) -> Bool {
        let selector = NSSelectorFromString("presentDrawable:")
        guard let method = class_getInstanceMethod(cls, selector) else { return false }
        originalPresentDrawableIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject, AnyObject) -> Void = { commandBuffer, drawable in
            AirPlayMetalFrameTap.shared.handleCommandBufferPresent(commandBuffer: commandBuffer, drawable: drawable)
            if let original = originalPresentDrawableIMP {
                let call = unsafeBitCast(original, to: PresentDrawableFn.self)
                call(commandBuffer, selector, drawable)
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
        return true
    }

    private func hookCommandPresentAtTime(on cls: AnyClass) -> Bool {
        let selector = NSSelectorFromString("presentDrawable:atTime:")
        guard let method = class_getInstanceMethod(cls, selector) else { return false }
        originalPresentDrawableAtTimeIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject, AnyObject, CFTimeInterval) -> Void = { commandBuffer, drawable, time in
            AirPlayMetalFrameTap.shared.handleCommandBufferPresent(commandBuffer: commandBuffer, drawable: drawable)
            if let original = originalPresentDrawableAtTimeIMP {
                let call = unsafeBitCast(original, to: PresentDrawableTimeFn.self)
                call(commandBuffer, selector, drawable, time)
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
        return true
    }

    private func hookCommandPresentAfterMinimumDuration(on cls: AnyClass) -> Bool {
        let selector = NSSelectorFromString("presentDrawable:afterMinimumDuration:")
        guard let method = class_getInstanceMethod(cls, selector) else { return false }
        originalPresentDrawableAfterIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject, AnyObject, CFTimeInterval) -> Void = { commandBuffer, drawable, duration in
            AirPlayMetalFrameTap.shared.handleCommandBufferPresent(commandBuffer: commandBuffer, drawable: drawable)
            if let original = originalPresentDrawableAfterIMP {
                let call = unsafeBitCast(original, to: PresentDrawableTimeFn.self)
                call(commandBuffer, selector, drawable, duration)
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
        return true
    }

    private func installDrawablePresentHooksIfNeededLocked(drawable: AnyObject) {
        guard let cls = object_getClass(drawable) else { return }
        let name = NSStringFromClass(cls)
        if hookedDrawableClassNames.contains(name) { return }
        hookedDrawableClassNames.insert(name)
        var hooked = false
        hooked = hookDrawablePresent(on: cls) || hooked
        hooked = hookDrawablePresentAtTime(on: cls) || hooked
        hooked = hookDrawablePresentAfterMinimumDuration(on: cls) || hooked
        if hooked {
            presentHookReady = true
        }
    }

    private func hookDrawablePresent(on cls: AnyClass) -> Bool {
        let selector = NSSelectorFromString("present")
        guard let method = class_getInstanceMethod(cls, selector) else { return false }
        originalDrawablePresentIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject) -> Void = { drawable in
            let presentOriginal = {
                if let original = originalDrawablePresentIMP {
                    let call = unsafeBitCast(original, to: DrawablePresentFn.self)
                    call(drawable, selector)
                }
                AirPlayMetalFrameTap.shared.forgetDrawable(drawable)
            }
            let deferred = AirPlayMetalFrameTap.shared.handleDrawablePresent(drawable: drawable, presentOriginal: presentOriginal)
            if !deferred {
                presentOriginal()
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
        return true
    }

    private func hookDrawablePresentAtTime(on cls: AnyClass) -> Bool {
        let selector = NSSelectorFromString("presentAtTime:")
        guard let method = class_getInstanceMethod(cls, selector) else { return false }
        originalDrawablePresentAtTimeIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject, CFTimeInterval) -> Void = { drawable, time in
            let presentOriginal = {
                if let original = originalDrawablePresentAtTimeIMP {
                    let call = unsafeBitCast(original, to: DrawablePresentTimeFn.self)
                    call(drawable, selector, time)
                }
                AirPlayMetalFrameTap.shared.forgetDrawable(drawable)
            }
            let deferred = AirPlayMetalFrameTap.shared.handleDrawablePresent(drawable: drawable, presentOriginal: presentOriginal)
            if !deferred {
                presentOriginal()
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
        return true
    }

    private func hookDrawablePresentAfterMinimumDuration(on cls: AnyClass) -> Bool {
        let selector = NSSelectorFromString("presentAfterMinimumDuration:")
        guard let method = class_getInstanceMethod(cls, selector) else { return false }
        originalDrawablePresentAfterIMP = method_getImplementation(method)
        let block: @convention(block) (AnyObject, CFTimeInterval) -> Void = { drawable, duration in
            let presentOriginal = {
                if let original = originalDrawablePresentAfterIMP {
                    let call = unsafeBitCast(original, to: DrawablePresentTimeFn.self)
                    call(drawable, selector, duration)
                }
                AirPlayMetalFrameTap.shared.forgetDrawable(drawable)
            }
            let deferred = AirPlayMetalFrameTap.shared.handleDrawablePresent(drawable: drawable, presentOriginal: presentOriginal)
            if !deferred {
                presentOriginal()
            }
        }
        method_setImplementation(method, imp_implementationWithBlock(block))
        return true
    }
}

/// Shows the copied game texture on the TV. Uses this view's own nextDrawable, not the play layer.
final class AirPlayMetalTextureView: MTKView {
    private var displayQueue: MTLCommandQueue?
    private var latestTexture: MTLTexture?

    override init(frame: CGRect, device: MTLDevice?) {
        super.init(frame: frame, device: device)
        configure()
    }

    required init(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    func show(_ texture: MTLTexture?) {
        latestTexture = texture
        if let texture {
            AirPlayMetalFrameTap.shared.holdDisplayedTexture(texture)
        }
        presentLatestTexture()
    }

    private func configure() {
        isPaused = true
        enableSetNeedsDisplay = false
        framebufferOnly = true
        backgroundColor = .black
        isOpaque = true
        contentMode = .scaleAspectFit
        if let metalLayer = layer as? CAMetalLayer {
            metalLayer.contentsGravity = .resizeAspect
        }
        autoResizeDrawable = false
        displayQueue = device?.makeCommandQueue()
    }

    private func presentLatestTexture() {
        guard let texture = latestTexture,
              let layer = layer as? CAMetalLayer else {
            if let texture = latestTexture {
                AirPlayMetalFrameTap.shared.releaseDisplayedTexture(texture)
            }
            return
        }
        if layer.pixelFormat != texture.pixelFormat {
            layer.pixelFormat = texture.pixelFormat
        }
        let size = CGSize(width: texture.width, height: texture.height)
        if layer.drawableSize != size {
            layer.drawableSize = size
        }
        guard let drawable = layer.nextDrawable() else {
            AirPlayMetalFrameTap.shared.releaseDisplayedTexture(texture)
            return
        }
        let destination = drawable.texture
        guard destination.width > 0, destination.height > 0 else {
            drawable.present()
            AirPlayMetalFrameTap.shared.releaseDisplayedTexture(texture)
            return
        }
        guard let queue = displayQueue ?? device?.makeCommandQueue(),
              let commandBuffer = queue.makeCommandBuffer(),
              let encoder = commandBuffer.makeBlitCommandEncoder() else {
            drawable.present()
            AirPlayMetalFrameTap.shared.releaseDisplayedTexture(texture)
            return
        }
        displayQueue = queue
        let width = min(texture.width, destination.width)
        let height = min(texture.height, destination.height)
        encoder.copy(from: texture,
                     sourceSlice: 0,
                     sourceLevel: 0,
                     sourceOrigin: MTLOrigin(x: 0, y: 0, z: 0),
                     sourceSize: MTLSize(width: width, height: height, depth: 1),
                     to: destination,
                     destinationSlice: 0,
                     destinationLevel: 0,
                     destinationOrigin: MTLOrigin(x: 0, y: 0, z: 0))
        encoder.endEncoding()
        let heldTexture = texture
        commandBuffer.addCompletedHandler { _ in
            AirPlayMetalFrameTap.shared.releaseDisplayedTexture(heldTexture)
        }
        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}

private typealias NextDrawableFn = @convention(c) (AnyObject, Selector) -> AnyObject?
private typealias PresentDrawableFn = @convention(c) (AnyObject, Selector, AnyObject) -> Void
private typealias PresentDrawableTimeFn = @convention(c) (AnyObject, Selector, AnyObject, CFTimeInterval) -> Void
private typealias DrawablePresentFn = @convention(c) (AnyObject, Selector) -> Void
private typealias DrawablePresentTimeFn = @convention(c) (AnyObject, Selector, CFTimeInterval) -> Void

private var originalNextDrawableIMP: IMP?
private var originalPresentDrawableIMP: IMP?
private var originalPresentDrawableAtTimeIMP: IMP?
private var originalPresentDrawableAfterIMP: IMP?
private var originalDrawablePresentIMP: IMP?
private var originalDrawablePresentAtTimeIMP: IMP?
private var originalDrawablePresentAfterIMP: IMP?
private var hookedDrawableClassNames = Set<String>()
