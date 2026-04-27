import Foundation
import SwiftUI

struct ShaderParameter: Identifiable, Equatable {
    let id: UUID
    let name: String
    let minValue: Float
    let maxValue: Float
    let defaultValue: Float
    var value: Float

    init(name: String, min: Float, max: Float, defaultValue: Float) {
        self.id = UUID()
        self.name = name
        self.minValue = min
        self.maxValue = max
        self.defaultValue = defaultValue
        self.value = defaultValue
    }
}

enum ShaderType: String, CaseIterable, Identifiable {
    case mandelbrot
    case julia
    case plasma
    case voronoi
    case interference

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .mandelbrot:   return "Mandelbrot"
        case .julia:        return "Julia Set"
        case .plasma:       return "Plasma Wave"
        case .voronoi:      return "Voronoi"
        case .interference: return "Wave Interference"
        }
    }

    var tagline: String {
        switch self {
        case .mandelbrot:   return "Infinite fractal depth — zoom forever"
        case .julia:        return "Parametric fractal with animated constant"
        case .plasma:       return "Trigonometric color waves brought to life"
        case .voronoi:      return "Cellular geometry — nature's own pattern"
        case .interference: return "Ripple collision from two point sources"
        }
    }

    var icon: String {
        switch self {
        case .mandelbrot:   return "infinity"
        case .julia:        return "sparkles"
        case .plasma:       return "waveform.path.ecg"
        case .voronoi:      return "hexagon"
        case .interference: return "circle.ripple"
        }
    }

    var accentColor: Color {
        switch self {
        case .mandelbrot:   return .blue
        case .julia:        return .purple
        case .plasma:       return .orange
        case .voronoi:      return .green
        case .interference: return .cyan
        }
    }

    var fragmentFunctionName: String { "\(rawValue)_fragment" }

    var supportsZoomPan: Bool {
        self == .mandelbrot || self == .julia
    }

    var defaultParameters: [ShaderParameter] {
        switch self {
        case .mandelbrot:
            return [
                ShaderParameter(name: "Max Iterations", min: 32, max: 512, defaultValue: 128),
                ShaderParameter(name: "Color Cycle",    min: 0.1, max: 6.0, defaultValue: 1.0),
            ]
        case .julia:
            return [
                ShaderParameter(name: "Real (Cx)",    min: -1.0,  max: 1.0, defaultValue: -0.7),
                ShaderParameter(name: "Imag (Cy)",    min: -1.0,  max: 1.0, defaultValue: 0.27015),
                ShaderParameter(name: "Color Cycle",  min: 0.1,   max: 6.0, defaultValue: 1.0),
            ]
        case .plasma:
            return [
                ShaderParameter(name: "Speed",       min: 0.1, max: 3.0, defaultValue: 1.0),
                ShaderParameter(name: "Scale",       min: 0.5, max: 6.0, defaultValue: 2.5),
                ShaderParameter(name: "Turbulence",  min: 1.0, max: 8.0, defaultValue: 3.0),
            ]
        case .voronoi:
            return [
                ShaderParameter(name: "Cell Count",    min: 2.0,  max: 20.0,  defaultValue: 8.0),
                ShaderParameter(name: "Drift Speed",   min: 0.0,  max: 2.0,   defaultValue: 0.5),
                ShaderParameter(name: "Border Width",  min: 0.0,  max: 0.12,  defaultValue: 0.02),
            ]
        case .interference:
            return [
                ShaderParameter(name: "Frequency 1",  min: 1.0, max: 20.0, defaultValue: 6.0),
                ShaderParameter(name: "Frequency 2",  min: 1.0, max: 20.0, defaultValue: 8.0),
                ShaderParameter(name: "Wave Speed",   min: 0.1, max: 4.0,  defaultValue: 1.5),
            ]
        }
    }
}

struct ShaderModel: Identifiable {
    let id: UUID
    let type: ShaderType
    var parameters: [ShaderParameter]
    var pan: CGPoint
    var zoom: Float

    init(type: ShaderType) {
        self.id = UUID()
        self.type = type
        self.parameters = type.defaultParameters
        self.pan = .zero
        self.zoom = 1.0
    }

    mutating func resetToDefaults() {
        parameters = type.defaultParameters
        pan = .zero
        zoom = 1.0
    }
}
