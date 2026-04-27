import simd

// Memory layout must match the Uniforms struct in Shaders.metal exactly.
struct Uniforms {
    var resolution: SIMD2<Float> = .zero
    var time: Float = 0
    var param1: Float = 0
    var param2: Float = 0
    var param3: Float = 0
    var param4: Float = 0
    var offset: SIMD2<Float> = .zero
    var zoom: Float = 1.0
}
