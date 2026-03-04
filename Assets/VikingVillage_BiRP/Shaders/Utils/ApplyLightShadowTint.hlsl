void ApplyLightShadowTint_float(
    float4 color,              // Your per-pixel final color (RGBA, input)
    float3 lightTint,          // Light (bright) area tint (RGB)
    float  lightTintStrength,  // 0–1 blend for lit area
    float3 shadowTint,         // Shadow (dark) area tint (RGB)
    float  shadowTintStrength, // 0–1 blend for shadow
    out float4 result          // Output tinted color (RGBA, preserves input alpha)
)
{
    // Calculate perceived luminance
    float luminance = dot(color.rgb, float3(0.2126, 0.7152, 0.0722));

    // Create masks for lit and shadowed areas
    float litMask = saturate(luminance * 2.0);
    float shadowMask = 1.0 - litMask;

    // Apply tints (stepwise, just like your original function)
    float3 tintedColor = color.rgb;
    tintedColor = lerp(tintedColor, tintedColor * lightTint, lightTintStrength * litMask);
    tintedColor = lerp(tintedColor, tintedColor * shadowTint, shadowTintStrength * shadowMask);

    result = float4(tintedColor, color.a); // preserve source alpha
}
