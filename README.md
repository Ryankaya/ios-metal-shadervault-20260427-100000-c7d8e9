# ShaderVault

A Metal-powered generative art studio for iOS. Five real-time GPU fragment shaders, each exposing live parameter controls so you can sculpt the visuals interactively.

## Feature: Metal (MTLDevice / MTKView / Fragment Shaders)

Metal is Apple's low-level GPU programming API. ShaderVault uses it to run five custom fragment shaders at 60 fps — each pixel's color is computed entirely on the GPU every frame.

### Shaders included

| Shader | What it renders |
|---|---|
| **Mandelbrot** | Classic escape-time fractal with smooth colouring; pinch-zoom + pan |
| **Julia Set** | Parametric sibling of Mandelbrot with animated complex constant |
| **Plasma Wave** | Superimposed sine waves producing vivid colour plasma |
| **Voronoi** | Animated cellular noise — drifting coloured cells with sharp borders |
| **Wave Interference** | Two orbiting point sources creating constructive / destructive ripple patterns |

## Architecture (MVVM)

```
Models/
  ShaderModel.swift       — ShaderType enum, ShaderParameter, ShaderModel
  Uniforms.swift          — GPU uniform struct (memory layout matches Shaders.metal)

ViewModels/
  ShaderGalleryViewModel  — @Published list of ShaderModel
  ShaderEditorViewModel   — parameter mutations, gesture math, uniform sync

Views/
  ShaderGalleryView       — LazyVGrid of shader cards
  ShaderCardView          — gradient thumbnail + metadata
  ShaderEditorView        — full-screen Metal canvas + parameter panel
  MetalView               — UIViewRepresentable wrapping MTKView
  ParameterControlView    — labelled slider with live numeric readout

Metal/
  MetalRenderer.swift     — MTKViewDelegate; builds MTLRenderPipelineState per shader
  Shaders.metal           — vertex_main + five fragment functions
```

## Apple Documentation

- **Metal Overview** — https://developer.apple.com/documentation/metal
- **MTKView** — https://developer.apple.com/documentation/metalkit/mtkview
- **MTLRenderPipelineState** — https://developer.apple.com/documentation/metal/mtlrenderpipelinestate
- **Metal Shading Language Specification** — https://developer.apple.com/metal/Metal-Shading-Language-Specification.pdf

## Requirements

- iOS 16.2+
- A Metal-capable device (all iPhones and iPads from 2013 onwards)
- Xcode 15+

## Building

```bash
xcodegen generate   # regenerate .xcodeproj if needed
open ShaderVault.xcodeproj
```

Select a real device or simulator with Metal support and run.
