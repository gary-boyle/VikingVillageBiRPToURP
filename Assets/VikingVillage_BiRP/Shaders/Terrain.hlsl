void TerrainBlend_float(
    float4 color1, float3 normal1, float4 sm1,
    float4 color2, float3 normal2, float4 sm2,
    float mask, float4 tint,
    out float3 Albedo, out float3 Normal, out float Smoothness, out float3 Specular
)
{
    // Blend Albedo
    float4 color = lerp(color1, color2, mask);
    // Blend Normal (normalized)
    float3 normal = normalize(lerp(normal1, normal2, mask));
    // Blend smoothness/metallic
    float4 sm = lerp(sm1, sm2, mask);

    // Outputs (apply tint to Albedo)
    Albedo = color.rgb * tint.rgb;
    Normal = normal;
    Smoothness = sm.a;
    Specular = sm.rgb;
}
