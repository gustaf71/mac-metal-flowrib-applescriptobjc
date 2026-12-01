#include <CoreImage/CoreImage.h>

using namespace metal;

extern "C" float4 flowingRibbons(float time, coreimage::destination dest) {
    float2 resolution = float2(900.0, 900.0);
    float2 p = dest.coord();
    float2 uv = p / resolution;
    float phase = 6.2831853 * fmod(time, 8.0) / 8.0;

    float3 color = mix(float3(0.001, 0.002, 0.012), float3(0.005, 0.014, 0.045), uv.y);
    float horizonGlow = exp(-pow((uv.y - 0.24) / 0.48, 2.0)) * exp(-pow((uv.x - 0.56) / 0.72, 2.0));
    color += float3(0.004, 0.012, 0.03) * horizonGlow;

    float centerY = 0.51
        + 0.17 * sin(6.2831853 * uv.x * 0.9 + phase)
        + 0.055 * sin(6.2831853 * uv.x * 2.1 - phase * 2.0 + 0.4);
    float bandWidth = 0.075 + 0.018 * sin(6.2831853 * uv.x - phase);
    float distanceFromBand = abs(uv.y - centerY);
    float band = 1.0 - smoothstep(bandWidth * 0.65, bandWidth * 1.2, distanceFromBand);
    float bandGlow = exp(-pow(distanceFromBand / 0.15, 2.0));
    float colorShift = 0.5 + 0.5 * sin(6.2831853 * uv.x + phase);
    float3 ribbonColor = mix(float3(0.08, 0.48, 0.92), float3(0.45, 0.22, 0.88), colorShift);
    color += ribbonColor * (band * 0.16 + bandGlow * 0.12);

    for (int i = 0; i < 7; ++i) {
        float strand = float(i);
        float offset = (strand - 3.0) * 0.017;
        float speed = float(1 + (i % 3));
        float path = centerY + offset
            + 0.009 * sin(6.2831853 * uv.x * (1.3 + strand * 0.07) + phase * speed + strand * 1.4);
        float distanceFromPath = abs(uv.y - path);
        float core = exp(-pow(distanceFromPath / 0.0018, 2.0));
        float glow = exp(-pow(distanceFromPath / 0.009, 2.0));
        float strandShift = 0.5 + 0.5 * sin(phase + strand * 0.8);
        float3 strandColor = mix(float3(0.18, 0.72, 1.0), float3(0.82, 0.56, 1.0), strandShift);
        color += strandColor * (core * 0.55 + glow * 0.10);
    }

    return float4(clamp(color, 0.0, 1.0), 1.0);
}
