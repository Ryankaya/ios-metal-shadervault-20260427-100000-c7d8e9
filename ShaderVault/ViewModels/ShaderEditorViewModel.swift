import Foundation
import Metal
import SwiftUI

@MainActor
final class ShaderEditorViewModel: ObservableObject {

    @Published var shader: ShaderModel
    @Published var showControls: Bool = true

    let renderer: MetalRenderer?

    init(shader: ShaderModel) {
        self.shader = shader
        if let device = MTLCreateSystemDefaultDevice() {
            let r = MetalRenderer(device: device)
            r?.currentType = shader.type
            self.renderer = r
        } else {
            self.renderer = nil
        }
        pushUniforms()
    }

    // MARK: - Parameter updates

    func updateParameter(at index: Int, to value: Float) {
        guard index < shader.parameters.count else { return }
        shader.parameters[index].value = value
        pushUniforms()
    }

    func resetToDefaults() {
        shader.resetToDefaults()
        pushUniforms()
    }

    // MARK: - Gesture updates

    func applyPanDelta(_ translation: CGSize) {
        let speed: Float = 0.002 / max(shader.zoom, 0.01)
        shader.pan.x -= CGFloat(Float(translation.width)  * speed)
        shader.pan.y += CGFloat(Float(translation.height) * speed)
        pushUniforms()
    }

    func applyZoom(_ scale: CGFloat) {
        shader.zoom = max(0.05, min(50_000, shader.zoom * Float(scale)))
        pushUniforms()
    }

    // MARK: - Private

    private func pushUniforms() {
        guard let renderer else { return }
        var u = Uniforms()
        u.offset = SIMD2<Float>(Float(shader.pan.x), Float(shader.pan.y))
        u.zoom   = shader.zoom
        let p = shader.parameters
        if p.count > 0 { u.param1 = p[0].value }
        if p.count > 1 { u.param2 = p[1].value }
        if p.count > 2 { u.param3 = p[2].value }
        if p.count > 3 { u.param4 = p[3].value }
        renderer.uniforms = u
    }
}
