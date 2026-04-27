import Foundation

@MainActor
final class ShaderGalleryViewModel: ObservableObject {
    @Published var shaders: [ShaderModel] = ShaderType.allCases.map(ShaderModel.init)
}
