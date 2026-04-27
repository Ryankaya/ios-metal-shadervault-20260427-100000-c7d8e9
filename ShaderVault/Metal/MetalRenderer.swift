import Metal
import MetalKit
import Foundation

final class MetalRenderer: NSObject, MTKViewDelegate {

    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private var pipelines: [ShaderType: MTLRenderPipelineState] = [:]
    private let startDate = Date()

    // Written from main thread, read from render thread — floats are ARM-atomic.
    var currentType: ShaderType = .mandelbrot
    var uniforms = Uniforms()

    init?(device: MTLDevice) {
        self.device = device
        guard let queue = device.makeCommandQueue() else { return nil }
        commandQueue = queue
        super.init()
        buildPipelines()
    }

    private func buildPipelines() {
        guard let library = device.makeDefaultLibrary() else {
            print("[ShaderVault] Metal default library not found.")
            return
        }
        guard let vertex = library.makeFunction(name: "vertex_main") else {
            print("[ShaderVault] vertex_main not found.")
            return
        }

        for type in ShaderType.allCases {
            guard let fragment = library.makeFunction(name: type.fragmentFunctionName) else {
                print("[ShaderVault] \(type.fragmentFunctionName) not found.")
                continue
            }
            let desc = MTLRenderPipelineDescriptor()
            desc.vertexFunction   = vertex
            desc.fragmentFunction = fragment
            desc.colorAttachments[0].pixelFormat = .bgra8Unorm
            do {
                pipelines[type] = try device.makeRenderPipelineState(descriptor: desc)
            } catch {
                print("[ShaderVault] Pipeline error for \(type): \(error)")
            }
        }
    }

    // MARK: - MTKViewDelegate

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard
            let pipeline   = pipelines[currentType],
            let drawable   = view.currentDrawable,
            let rpd        = view.currentRenderPassDescriptor,
            let cmdBuffer  = commandQueue.makeCommandBuffer(),
            let encoder    = cmdBuffer.makeRenderCommandEncoder(descriptor: rpd)
        else { return }

        uniforms.time = Float(Date().timeIntervalSince(startDate))
        uniforms.resolution = SIMD2<Float>(
            Float(view.drawableSize.width),
            Float(view.drawableSize.height)
        )

        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&uniforms,
                                  length: MemoryLayout<Uniforms>.stride,
                                  index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 6)
        encoder.endEncoding()
        cmdBuffer.present(drawable)
        cmdBuffer.commit()
    }
}
