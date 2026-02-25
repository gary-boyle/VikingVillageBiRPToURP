inline float unity_noise_randomValue (float2 uv)
{
    return frac(sin(dot(uv, float2(12.9898, 78.233)))*43758.5453);
}
        
inline float unity_noise_interpolate (float a, float b, float t)
{
    return (1.0-t)*a + (t*b);
}
        
inline float unity_valueNoise (float2 uv)
{
    float2 i = floor(uv);
    float2 f = frac(uv);
    f = f * f * (3.0 - 2.0 * f);
        
    uv = abs(frac(uv) - 0.5);
    float2 c0 = i + float2(0.0, 0.0);
    float2 c1 = i + float2(1.0, 0.0);
    float2 c2 = i + float2(0.0, 1.0);
    float2 c3 = i + float2(1.0, 1.0);
    float r0 = unity_noise_randomValue(c0);
    float r1 = unity_noise_randomValue(c1);
    float r2 = unity_noise_randomValue(c2);
    float r3 = unity_noise_randomValue(c3);
        
    float bottomOfGrid = unity_noise_interpolate(r0, r1, f.x);
    float topOfGrid = unity_noise_interpolate(r2, r3, f.x);
    float t = unity_noise_interpolate(bottomOfGrid, topOfGrid, f.y);
    return t;
}
        
float SimpleNoise(float2 UV, float Scale)
{
    float t = 0.0;
        
    float freq = pow(2.0, float(0));
    float amp = pow(0.5, float(3-0));
    t += unity_valueNoise(float2(UV.x*Scale/freq, UV.y*Scale/freq))*amp;
        
    freq = pow(2.0, float(1));
    amp = pow(0.5, float(3-1));
    t += unity_valueNoise(float2(UV.x*Scale/freq, UV.y*Scale/freq))*amp;
        
    freq = pow(2.0, float(2));
    amp = pow(0.5, float(3-2));
    t += unity_valueNoise(float2(UV.x*Scale/freq, UV.y*Scale/freq))*amp;
        
    return t;
}

void VertexNoiseDisplace_float(
    float3 position,      // OBJECT SPACE vertex position
    float time,
    float bendAmount,
    float amplitude,      // Your extra param, if wanted
    out float3 displacedPosition
)
{
    // Convert position to world if needed (pass from SG as worldpos)
    // worldPos *= float3(0.1,1,1);
    float3 worldPos = position * float3(0.1,1,1); // approximate for object mesh

    worldPos += time;

    float2 noiseUV = float2(worldPos.x, worldPos.z); // .rb in surface shader
    float noise = SimpleNoise(noiseUV, 1);
    noise = (noise * 2) - 1;

    float2 circleFactors = float2(sin(0.25), cos(0.25));
    float2 windDistortion = (circleFactors * noise) * 0.1;

    float4 combinedDistortion = float4(windDistortion.x, 0, windDistortion.y, 0);

    combinedDistortion *= bendAmount * max(position.y, 0); // position.y is object-space Y

    // Add this displacement to the original position
    displacedPosition = position + combinedDistortion.xyz;
}
