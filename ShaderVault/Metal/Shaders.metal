#include <metal_stdlib>
using namespace metal;

// Matches Uniforms.swift exactly (same memory layout).
struct Uniforms {
    float2 resolution;
    float  time;
    float  param1;
    float  param2;
    float  param3;
    float  param4;
    float2 offset;
    float  zoom;
};

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

// Full-screen triangle-pair covering clip space [-1,1].
vertex VertexOut vertex_main(uint vid [[vertex_id]]) {
    const float2 pos[6] = {
        float2(-1,-1), float2( 1,-1), float2(-1, 1),
        float2(-1, 1), float2( 1,-1), float2( 1, 1)
    };
    const float2 uvs[6] = {
        float2(0,1), float2(1,1), float2(0,0),
        float2(0,0), float2(1,1), float2(1,0)
    };
    VertexOut out;
    out.position = float4(pos[vid], 0, 1);
    out.uv = uvs[vid];
    return out;
}

// ── Shared helpers ───────────────────────────────────────────────────────────

float3 hsv2rgb(float3 c) {
    float4 K = float4(1.0, 2.0/3.0, 1.0/3.0, 3.0);
    float3 p = abs(fract(c.xxx + K.xyz) * 6.0 - K.www);
    return c.z * mix(K.xxx, clamp(p - K.xxx, 0.0, 1.0), c.y);
}

float2 cMul(float2 a, float2 b) {
    return float2(a.x*b.x - a.y*b.y, a.x*b.y + a.y*b.x);
}

// ── Mandelbrot ───────────────────────────────────────────────────────────────

fragment float4 mandelbrot_fragment(VertexOut in [[stage_in]],
                                    constant Uniforms &u [[buffer(0)]]) {
    float aspect = u.resolution.x / u.resolution.y;
    float2 c = (in.uv - 0.5) * float2(aspect, 1.0) * (3.5 / u.zoom)
               + float2(u.offset.x, u.offset.y);

    float2 z = float2(0.0);
    int maxIter = int(u.param1);
    int i = 0;
    for (; i < maxIter; i++) {
        if (dot(z, z) > 4.0) break;
        z = cMul(z, z) + c;
    }

    if (i == maxIter) return float4(0.0, 0.0, 0.0, 1.0);

    // Smooth colouring via escape-radius trick.
    float smooth_t = float(i) - log2(log2(dot(z, z))) + 4.0;
    float hue = (smooth_t / float(maxIter)) * u.param2 + u.time * 0.02;
    return float4(hsv2rgb(float3(hue, 0.85, 1.0)), 1.0);
}

// ── Julia Set ────────────────────────────────────────────────────────────────

fragment float4 julia_fragment(VertexOut in [[stage_in]],
                               constant Uniforms &u [[buffer(0)]]) {
    float aspect = u.resolution.x / u.resolution.y;
    float2 z = (in.uv - 0.5) * float2(aspect, 1.0) * (3.0 / u.zoom)
               + float2(u.offset.x, u.offset.y);
    float2 c = float2(u.param1, u.param2);

    int maxIter = 200;
    int i = 0;
    for (; i < maxIter; i++) {
        if (dot(z, z) > 4.0) break;
        z = cMul(z, z) + c;
    }

    if (i == maxIter) return float4(0.0, 0.0, 0.0, 1.0);

    float smooth_t = float(i) - log2(log2(dot(z, z))) + 4.0;
    float hue = (smooth_t / float(maxIter)) * u.param3 + u.time * 0.04;
    return float4(hsv2rgb(float3(hue, 0.9, 1.0)), 1.0);
}

// ── Plasma Wave ──────────────────────────────────────────────────────────────

fragment float4 plasma_fragment(VertexOut in [[stage_in]],
                                constant Uniforms &u [[buffer(0)]]) {
    float2 uv  = in.uv * u.param2;         // scale
    float  t   = u.time * u.param1;        // speed
    float  turb = u.param3;

    float v = sin(uv.x + t)
            + sin(uv.y + t * 0.7)
            + sin((uv.x + uv.y) * turb * 0.3 + t * 0.9);
    float cx = uv.x + sin(t * 0.31) * 3.0;
    float cy = uv.y + cos(t * 0.37) * 3.0;
    v += sin(sqrt(cx*cx + cy*cy) + t);
    v = (v + 4.0) / 8.0;

    return float4(hsv2rgb(float3(v, 0.82, 1.0)), 1.0);
}

// ── Voronoi ──────────────────────────────────────────────────────────────────

float2 hash2v(float2 p) {
    return fract(sin(float2(dot(p, float2(127.1, 311.7)),
                            dot(p, float2(269.5, 183.3)))) * 43758.5453);
}

fragment float4 voronoi_fragment(VertexOut in [[stage_in]],
                                  constant Uniforms &u [[buffer(0)]]) {
    float2 uv = in.uv * u.param1;
    float2 ip = floor(uv);
    float2 fp = fract(uv);

    float minDist = 8.0;
    float2 minCell = float2(0.0);

    for (int j = -1; j <= 1; j++) {
        for (int i2 = -1; i2 <= 1; i2++) {
            float2 nb   = float2(i2, j);
            float2 cell = ip + nb;
            float2 pt   = hash2v(cell);
            pt = 0.5 + 0.5 * sin(u.time * u.param2 + 6.2832 * pt);
            float2 diff = nb + pt - fp;
            float  dist = length(diff);
            if (dist < minDist) {
                minDist  = dist;
                minCell  = cell;
            }
        }
    }

    float3 cellColor = hsv2rgb(float3(hash2v(minCell).x, 0.75, 0.9));
    float  border    = smoothstep(u.param3, u.param3 + 0.008, minDist);
    float3 color     = mix(float3(1.0), cellColor, border);
    return float4(color, 1.0);
}

// ── Wave Interference ────────────────────────────────────────────────────────

fragment float4 interference_fragment(VertexOut in [[stage_in]],
                                       constant Uniforms &u [[buffer(0)]]) {
    float2 uv = in.uv * 2.0 - 1.0;
    uv.x *= u.resolution.x / u.resolution.y;

    float f1 = u.param1;
    float f2 = u.param2;
    float t  = u.time * u.param3;

    // Two sources orbit each other slowly.
    float2 s1 = float2( cos(t * 0.22), sin(t * 0.17)) * 0.55;
    float2 s2 = float2(-cos(t * 0.19), -sin(t * 0.23)) * 0.55;

    float d1 = length(uv - s1) * f1;
    float d2 = length(uv - s2) * f2;

    float wave = 0.5 * sin(d1 - t * 3.0)
               + 0.5 * sin(d2 - t * 3.0);
    wave = wave * 0.5 + 0.5;

    // Highlight constructive/destructive extremes.
    float highlight = pow(abs(wave - 0.5) * 2.0, 2.0);
    float hue = wave * 0.6 + u.time * 0.04;
    float sat = 0.7 + highlight * 0.3;
    float val = 0.6 + highlight * 0.4;

    return float4(hsv2rgb(float3(hue, sat, val)), 1.0);
}
