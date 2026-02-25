void LitSSS_Surf_float(
    float3 normal,
    float3 tangentNormal,
    float3 worldNormal,
    float3 worldTangent,
    float3 worldBiTangent,
    float3 viewDir,
    float3 lightDir,
    float3 lightColor,
    float shadowAttentuation,
    float thicknessMap,
    float4 tint,
    float smoothness,
    float ao,
    float4 thicknessRemap,
    float4 mask,
    float4 baseColor,
    float isFrontFace,
    
    out float3 emission,
    out float3 albedo,
    out float alpha,
    out float metallic,
    out float smoothnessOut,
    out float occlusion,
    out float3 resultNormal
)
{
    float3 n = normal * (isFrontFace*2.0-1.0);

    // Transpose Tangent Space
    float3x3 transposeTangent =
        transpose(float3x3(worldTangent, worldBiTangent, worldNormal));
    float3 worldSpaceDetailNormal =
        normalize(mul(n, transposeTangent));
    

    float sssFactor = dot(viewDir, -lightDir) * abs(dot(lightDir, worldSpaceDetailNormal));
    float factorA = saturate((sssFactor - 0.95)*20); //Remap 0.95-1 to 0-1
    float factorB = saturate((sssFactor + 1.5)*0.4); //Remap -1.5-1 to 0-1
    factorB = pow(factorB, 5);
    sssFactor = max(max(factorA, factorB), 0.05);
    
    float3 sssTint = thicknessRemap.rgb * sssFactor;
    float shadowMax = max(shadowAttentuation, 0.05);

    sssTint *= lightColor;
    sssTint *= thicknessRemap.r;

    sssTint *= shadowMax;
    
    emission = sssTint;
    metallic = mask.r;
    smoothnessOut = mask.a * smoothness;
    albedo = baseColor * tint.rgb;
    occlusion = max(1.0 - ao, mask.g);
    resultNormal = tangentNormal * (isFrontFace * 2.0 - 1.0);
    alpha = baseColor.a;
}

