#include <metal_stdlib>
#include <SwiftUI/SwiftUI_Metal.h>
using namespace metal;

[[ stitchable ]] half4 auroraFlow(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
    float2 uv = (position - bounds.xy) / bounds.zw;
    float wave1 = sin(uv.x * 3.1 + time * 0.35 + sin(uv.y * 4.3 - time * 0.22) * 1.4);
    float wave2 = sin(uv.y * 2.7 - time * 0.28 + sin(uv.x * 3.9 + time * 0.31) * 1.2);
    float mixAB = smoothstep(-1.2, 1.2, wave1 + wave2 * 0.6);
    float mixC = smoothstep(0.55, 1.35, wave2 - wave1 * 0.4);
    half4 result = mix(colorA, colorB, half(mixAB));
    result = mix(result, colorC, half(mixC * 0.65));
    return half4(result.rgb * color.a, color.a);
}

[[ stitchable ]] half4 holographicSheen(float2 position, half4 color, float4 bounds, float time, float intensity) {
    float2 uv = (position - bounds.xy) / bounds.zw;
    float diagonal = (uv.x + uv.y) * 0.5;
    float band = fract(diagonal - time * 0.12);
    float sheen = smoothstep(0.40, 0.50, band) * smoothstep(0.60, 0.50, band);
    float3 rainbow = 0.5 + 0.5 * cos(6.28318 * (diagonal + time * 0.05) + float3(0.0, 2.1, 4.2));
    half3 result = color.rgb + half3(rainbow) * half(sheen * intensity) * color.a;
    return half4(result, color.a);
}

static float dissolveHash(float2 point) {
    return fract(sin(dot(point, float2(127.1, 311.7))) * 43758.5453);
}

[[ stitchable ]] half4 noiseDissolve(float2 position, SwiftUI::Layer layer, float progress, float cellSize, half4 edgeColor) {
    float2 cell = floor(position / cellSize);
    float threshold = dissolveHash(cell);
    float visible = smoothstep(progress - 0.05, progress + 0.05, threshold);
    float edge = clamp(1.0 - abs(threshold - progress) / 0.08, 0.0, 1.0);
    half4 color = layer.sample(position);
    half4 result = half4(color.rgb, color.a) * half(visible);
    result.rgb += edgeColor.rgb * half(edge * step(0.001, progress) * step(progress, 0.999)) * color.a;
    return result;
}

[[ stitchable ]] half4 renewedGrainField(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
    float2 uv = (position - bounds.xy) / bounds.zw;
    float drift = sin(uv.x * 2.2 + time * 0.07) * 0.5 + cos(uv.y * 1.8 - time * 0.05) * 0.5;
    float mixAB = smoothstep(-0.9, 0.9, drift + (uv.x - uv.y) * 0.7);
    float glow = smoothstep(0.85, 0.0, distance(uv, float2(0.72 + 0.06 * sin(time * 0.09), 0.28)));
    half4 result = mix(colorA, colorB, half(mixAB));
    result = mix(result, colorC, half(glow * 0.45));
    float grain = fract(sin(dot(position + fract(time) * 17.0, float2(12.9898, 78.233))) * 43758.5453);
    result.rgb += half3((grain - 0.5) * 0.045);
    return half4(result.rgb * color.a, color.a);
}

static float2 renewedCausticHash(float2 point) {
    return fract(sin(float2(dot(point, float2(127.1, 311.7)), dot(point, float2(269.5, 183.3)))) * 43758.5453);
}
[[ stitchable ]] half4 renewedOceanCaustics(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
    float2 uv = (position - bounds.xy) / bounds.zw;
    uv.x *= bounds.z / max(bounds.w, 1.0);
    float2 scaled = uv * 7.0;
    float2 cell = floor(scaled);
    float2 local = fract(scaled);
    float nearest = 8.0;
    float second = 8.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            float2 neighbor = float2(float(x), float(y));
            float2 seed = renewedCausticHash(cell + neighbor);
            seed = 0.5 + 0.42 * sin(time * 0.45 + 6.28318 * seed);
            float dist = length(neighbor + seed - local);
            if (dist < nearest) {
                second = nearest;
                nearest = dist;
            } else if (dist < second) {
                second = dist;
            }
        }
    }
    float edge = smoothstep(0.16, 0.0, second - nearest);
    float depth = smoothstep(1.1, 0.1, nearest);
    half4 result = mix(colorA, colorB, half(depth * 0.75));
    result.rgb += colorC.rgb * half(edge * 0.55);
    return half4(result.rgb * color.a, color.a);
}

static float renewedAuroraHash(float2 point) {
    return fract(sin(dot(point, float2(127.1, 311.7))) * 43758.5453);
}
[[ stitchable ]] half4 renewedNorthernLights(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
    float2 uv = (position - bounds.xy) / bounds.zw;
    float curtain = sin(uv.x * 5.0 + time * 0.10 + sin(uv.x * 11.0 - time * 0.07) * 1.3);
    float bandCenter = 0.30 + 0.13 * curtain;
    float band = smoothstep(0.34, 0.0, abs(uv.y - bandCenter));
    float rays = 0.55 + 0.45 * sin(uv.x * 160.0 + sin(uv.x * 23.0 + time * 0.16) * 6.0);
    float fade = smoothstep(0.95, 0.25, uv.y);
    half4 result = colorA;
    result = mix(result, colorB, half(band * rays * fade * 0.85));
    result = mix(result, colorC, half(band * smoothstep(0.10, 0.0, abs(uv.y - bandCenter + 0.10)) * 0.55));
    float2 starCell = floor(position / 3.0);
    float star = step(0.9985, renewedAuroraHash(starCell)) * smoothstep(0.7, 0.1, uv.y);
    result.rgb += half3(star * 0.8);
    return half4(result.rgb * color.a, color.a);
}

[[ stitchable ]] half4 renewedWaterSurface(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
    float2 uv = (position - bounds.xy) / bounds.zw;
    uv.x *= bounds.z / max(bounds.w, 1.0);
    float2 warped = uv + 0.08 * float2(sin(uv.y * 6.0 + time * 0.35), cos(uv.x * 5.0 - time * 0.28));
    float waveA = sin((warped.x + warped.y) * 22.0 - time * 0.8);
    float waveB = sin(length(warped - float2(0.35, 0.4)) * 34.0 - time * 0.6);
    float web = pow(clamp(1.0 - abs(waveA * waveB), 0.0, 1.0), 6.0);
    float depth = smoothstep(0.0, 1.0, uv.y);
    half4 result = mix(colorA, colorB, half(depth * 0.8));
    result.rgb += colorC.rgb * half(web * 0.6);
    return half4(result.rgb * color.a, color.a);
}

[[ stitchable ]] half4 renewedThinFilm(float2 position, half4 color, float4 bounds, float time, half4 colorA, half4 colorB, half4 colorC) {
    float2 uv = (position - bounds.xy) / bounds.zw;
    float thickness = 0.5 + 0.5 * sin(uv.x * 4.0 + uv.y * 3.0 + time * 0.12 + sin(uv.y * 7.0 - time * 0.08) * 1.6);
    float band = sin(thickness * 18.85);
    half4 result = mix(colorA, colorB, half(smoothstep(-1.0, 1.0, band)));
    result = mix(result, colorC, half(smoothstep(0.55, 1.0, sin(thickness * 12.56 + 2.1)) * 0.5));
    float sheen = smoothstep(0.75, 0.0, distance(uv, float2(0.30, 0.22)));
    result.rgb += half3(sheen * 0.10);
    return half4(result.rgb * color.a, color.a);
}
