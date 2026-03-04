float2 hash22(float2 p)
{
    p = float2(dot(p, float2(127.1, 311.7)), dot(p, float2(269.5, 183.3)));
    return -1.0 + 2.0 * frac(sin(p) * 43758.5453123);
}

float perlin(float2 p)
{
    float2 pi = floor(p);
    float2 pf = p - pi;
    float2 w = pf * pf * (3.0 - 2.0 * pf);
    
    float2 g00 = hash22(pi);
    float2 g10 = hash22(pi + float2(1.0, 0.0));
    float2 g01 = hash22(pi + float2(0.0, 1.0));
    float2 g11 = hash22(pi + float2(1.0, 1.0));
    
    float n00 = dot(g00, pf);
    float n10 = dot(g10, pf - float2(1.0, 0.0));
    float n01 = dot(g01, pf - float2(0.0, 1.0));
    float n11 = dot(g11, pf - float2(1.0, 1.0));
    
    return lerp(lerp(n00, n10, w.x), lerp(n01, n11, w.x), w.y);
}

// Animated FBM - each octave gets time-based offset
float fbmAnimated(float2 p, float time, int octaves, float lacunarity, float gain)
{
    float value = 0.0;
    float amplitude = 1.0;
    float frequency = 1.0;
    
    for(int i = 0; i < octaves; i++)
    {
        // Each octave rotates at different speed
        float angle = time * 0.1 * (i + 1);
        float2x2 rot = float2x2(cos(angle), -sin(angle), sin(angle), cos(angle));
        float2 offset = mul(rot, float2(time * 0.05 * (i + 1), 0));
        
        value += amplitude * perlin((p + offset) * frequency);
        frequency *= lacunarity;
        amplitude *= gain;
    }
    
    return value;
}

void PerlinNormalMapAnimated_float(
    float2 UV, 
    float Scale,
    float Time,
    float Strength, 
    float Octaves,
    float Lacunarity, 
    float Gain,
    out float3 Normal)
{
    int octaves = (int)Octaves;
    
    float2 uv = UV * Scale;
    float offset = 0.01;
    
    float h = fbmAnimated(uv, Time, octaves, Lacunarity, Gain);
    float hX = fbmAnimated(uv + float2(offset, 0.0), Time, octaves, Lacunarity, Gain);
    float hY = fbmAnimated(uv + float2(0.0, offset), Time, octaves, Lacunarity, Gain);
    
    float dX = (hX - h) / offset;
    float dY = (hY - h) / offset;
    
    float3 normal = normalize(float3(-dX * Strength, -dY * Strength, 1.0));
    Normal = normal * 0.5 + 0.5;
}
