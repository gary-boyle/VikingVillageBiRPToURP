// FullSurfaceShaderMath_TBN.hlsl

float3 UnpackNormalScale2(float4 n, float scale)
{
    // Unpack Unity-style normal map (xyz in tangent space)
    float3 tnormal = n.xyz * 2.0 - 1.0;
    tnormal.xy *= scale;
    return normalize(tnormal);
}

float3 BlendNormals(float3 baseNormal, float3 detailNormal)
{
    // Simple blend as in the surface shader
    return normalize(float3(
        baseNormal.xy + detailNormal.xy,
        baseNormal.z * detailNormal.z
    ));
}

void FullSurfaceShaderMath_TBN_float(
    // Albedo/blending:
    float4 mainTexColor,
    float4 colorParam,
    float4 detailAlbedoColor,
    float  detailAlbedoStrength,

    // Normal blending:
    float4 bumpMapColor,
    float  bumpScale,
    float4 detailNormalColor,
    float  detailNormalScale,
    float3 blendedNormalTransformed,

    // PBR
    float4 metallicGlossColor,
    float  metallic,
    float  glossiness,
    float4 occlusionColor,
    float  occlusionStrength,
    float4 emissionColor,
    float4 emissionParam, // Emission color

    float3 viewDirWS,     // Normalized viewDir, world

    // Rim/Fresnel
    float4 rimColor, float rimPower, float rimIntensity, float rimOcclusionPower, float rimSmoothnessInfluence,

    
    // Outputs:
    out float4 OutAlbedo,
    out float3 OutNormalWS,
    out float OutMetallic,
    out float OutSmoothness,
    out float OutOcclusion,
    out float4 OutEmission
)
{
    // --- Albedo ---
    float4 albedo = mainTexColor * colorParam;
    float3 detailRgb = (detailAlbedoColor.rgb - 0.5) * detailAlbedoStrength;
    albedo.rgb = albedo.rgb + albedo.rgb * detailRgb;

    // --- Blend Normals (tangent space) ---
    float3 baseN   = UnpackNormalScale2(bumpMapColor,      bumpScale);
    float3 detailN = UnpackNormalScale2(detailNormalColor,  detailNormalScale);
    float3 blendedTS = BlendNormals(baseN, detailN);
    
    // --- Metallic/Smoothness ---
    float metallicVal   = metallicGlossColor.r * metallic;
    float smoothnessVal = metallicGlossColor.a * glossiness;

    // --- Occlusion ---
    float occ_linear = lerp(1.0, occlusionColor.r, occlusionStrength);

    // --- Emission Base ---
    float3 emissionBase = emissionColor.rgb * emissionParam.rgb;

    // --- Rim Lighting ---
    float rimDot = 1.0 - saturate(dot(normalize(viewDirWS), blendedNormalTransformed));
    float rim    = pow(rimDot, rimPower);
    float rimOccMask = pow(occ_linear, rimOcclusionPower);
    float rimSmoothMask = lerp(1.0, smoothnessVal, rimSmoothnessInfluence);
    float3 rimEmission = rimColor.rgb * rim * rimIntensity * rimOccMask * rimSmoothMask;
    
    float3 emissionResult = emissionBase + rimEmission;

    // --- Outputs ---
    OutAlbedo     = float4(albedo.rgb, albedo.a);
    OutNormalWS   = blendedTS; // This is your final world normal

    OutMetallic   = metallicVal;
    OutSmoothness = smoothnessVal;
    OutOcclusion  = occ_linear;
    OutEmission   = float4(emissionResult, 1);
}
