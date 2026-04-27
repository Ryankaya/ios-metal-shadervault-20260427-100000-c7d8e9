import SwiftUI

struct ShaderEditorView: View {
    @StateObject private var viewModel: ShaderEditorViewModel
    @State private var lastDragOffset: CGSize = .zero

    init(shader: ShaderModel) {
        _viewModel = StateObject(wrappedValue: ShaderEditorViewModel(shader: shader))
    }

    // MARK: - Body

    var body: some View {
        ZStack(alignment: .bottom) {
            metalCanvas
            if viewModel.showControls {
                controlsPanel
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.38, dampingFraction: 0.82), value: viewModel.showControls)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .navigationTitle(viewModel.shader.type.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbar { toolbarItems }
    }

    // MARK: - Metal canvas

    @ViewBuilder
    private var metalCanvas: some View {
        if let renderer = viewModel.renderer {
            MetalView(renderer: renderer)
                .ignoresSafeArea()
                .gesture(panGesture)
                .gesture(zoomGesture)
                .onTapGesture(count: 2) {
                    withAnimation { viewModel.showControls.toggle() }
                }
        } else {
            Color.black.ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "exclamationmark.triangle")
                    .font(.largeTitle)
                    .foregroundStyle(.yellow)
                Text("Metal is not available on this device.")
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
            }
        }
    }

    // MARK: - Gestures

    private var panGesture: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { value in
                guard viewModel.shader.type.supportsZoomPan else { return }
                let delta = CGSize(
                    width: value.translation.width  - lastDragOffset.width,
                    height: value.translation.height - lastDragOffset.height
                )
                lastDragOffset = value.translation
                viewModel.applyPanDelta(delta)
            }
            .onEnded { _ in lastDragOffset = .zero }
    }

    private var zoomGesture: some Gesture {
        MagnificationGesture()
            .onChanged { scale in
                guard viewModel.shader.type.supportsZoomPan else { return }
                viewModel.applyZoom(scale)
            }
    }

    // MARK: - Controls panel

    private var controlsPanel: some View {
        VStack(spacing: 0) {
            // Drag handle
            Capsule()
                .fill(Color.white.opacity(0.35))
                .frame(width: 36, height: 4)
                .padding(.top, 10)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Text("Parameters")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .padding(.top, 6)

                    ForEach(viewModel.shader.parameters.indices, id: \.self) { idx in
                        let p = viewModel.shader.parameters[idx]
                        ParameterControlView(
                            name: p.name,
                            range: Double(p.minValue)...Double(p.maxValue),
                            value: Binding(
                                get: { viewModel.shader.parameters[idx].value },
                                set: { viewModel.updateParameter(at: idx, to: Float($0)) }
                            )
                        )
                    }

                    if viewModel.shader.type.supportsZoomPan {
                        HStack(spacing: 6) {
                            Image(systemName: "hand.pinch")
                            Text("Pinch to zoom  ·  Drag to pan")
                        }
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.5))
                        .padding(.top, 2)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 44)
            }
            .frame(maxHeight: 300)
        }
        .background(.ultraThinMaterial.opacity(0.95))
        .background(Color.black.opacity(0.55))
        .clipShape(UnevenRoundedRectangle(
            topLeadingRadius: 22, bottomLeadingRadius: 0,
            bottomTrailingRadius: 0, topTrailingRadius: 22
        ))
        .padding(.horizontal, 0)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                viewModel.resetToDefaults()
            } label: {
                Image(systemName: "arrow.counterclockwise")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                withAnimation { viewModel.showControls.toggle() }
            } label: {
                Image(systemName: viewModel.showControls ? "chevron.down.circle.fill" : "slider.horizontal.3")
            }
        }
    }
}
