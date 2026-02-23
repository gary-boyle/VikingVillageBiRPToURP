// Upgrade NOTE: replaced '_Object2World' with 'unity_ObjectToWorld'

// Upgrade NOTE: replaced '_Object2World' with 'unity_ObjectToWorld'


Shader "Custom/LitSSS"
{
    Properties
    {
        _BaseColorMap ("Albedo", 2D) = "white" {}
        _Tint ("Tint", Color) = (1,1,1,1)
        _MaskMap ("Mask Map", 2D) = "white" {}
        _Smoothness("Smoothness", Range(0,1)) = 1
        _BumpMap ("Normal Map", 2D) = "bump" {}
        _BendAmount ("Bend Amount", Float) = 1
        _AO ("AO", Range(0,1)) = 1
        _ThicknessRemap ("Thickness Remap", Color) = (0.5,1,0,0)
        _ThicknessMap ("Thickness Map", 2D) = "white"
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 200
        Cull Off

        CGPROGRAM
        // Physically based Standard lighting model, and enable shadows on all light types
        #pragma surface surf Custom vertex:vert addshadow fullforwardshadows
        #include "UnityPBSLighting.cginc"
        

        // Use shader model 3.0 target, to get nicer looking lighting
        #pragma target 3.5

        sampler2D _BaseColorMap;
        sampler2D _MaskMap;
        sampler2D _BumpMap;
        sampler2D _ThicknessMap;
        struct Input
        {
            float2 uv_BaseColorMap;
            float3 WorldSpaceTangent;
            float3 WorldSpaceBiTangent;
            float3 WorldSpaceNormal;
            float3 WorldSpaceViewDirection;
            float4 screenPos;
            float IsFacing:VFACE;
        };

        fixed4 _Tint;
        half _Smoothness;
        half _AO;
        half _BendAmount;
        fixed4 _ThicknessRemap;

        // Add instancing support for this shader. You need to check 'Enable Instancing' on materials that use the shader.
        // See https://docs.unity3d.com/Manual/GPUInstancing.html for more information about instancing.
        // #pragma instancing_options assumeuniformscaling
        UNITY_INSTANCING_BUFFER_START(Props)
            // put more per-instance properties here
        UNITY_INSTANCING_BUFFER_END(Props)
        
        //Start quote from shadergraph simple noise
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
        //End quote
        
        inline half4 LightingCustom(SurfaceOutputStandard s, half3 lightDir, UnityGI gi)
        {
            half4 litFractal = LightingStandard(s, lightDir, gi);
            return litFractal + half4(s.Emission * gi.light.color, 1); //light color multiplied here to include shadows
        }
        
        inline void LightingCustom_GI(SurfaceOutputStandard s, UnityGIInput data, inout UnityGI gi)
        {
            LightingStandard_GI(s, data, gi);
        }
        
        void vert (inout appdata_full v, out Input o) {
            half3 objectPos = v.vertex;
            half3 worldPos = mul(unity_ObjectToWorld, objectPos);
            
            worldPos *= half3(0.1,1,1);
            worldPos += _Time;
            half2 noiseUV = worldPos.rb;
            half noise = SimpleNoise(noiseUV, 1);
            noise = (noise * 2) - 1;
            
            half2 cirkleFactors = half2(sin(0.25), cos(0.25));
            
            half2 windDistortion = (cirkleFactors * noise)*0.1;
            
            half4 combinedDistortion = half4(windDistortion.r,0,windDistortion.g,0);
            
            combinedDistortion *= _BendAmount * max(objectPos.y, 0);
            
            v.vertex += combinedDistortion;
            //v.normal = -v.normal;
            UNITY_INITIALIZE_OUTPUT(Input,o);
            o.WorldSpaceNormal = UnityObjectToWorldNormal(v.normal);
            o.WorldSpaceTangent = UnityObjectToWorldDir(v.tangent);
            o.WorldSpaceBiTangent = cross( o.WorldSpaceNormal, o.WorldSpaceTangent ) * v.tangent.w;
            o.WorldSpaceViewDirection = normalize(_WorldSpaceCameraPos.xyz - mul(unity_ObjectToWorld, v.vertex).xyz);
        }

        void surf (Input IN, inout SurfaceOutputStandard o)
        {
            // Albedo comes from a texture tinted by color
            fixed4 colorMap = tex2D (_BaseColorMap, IN.uv_BaseColorMap);
            clip(colorMap.a * _Tint.a - 0.5);
            float3 normal = UnpackNormal(tex2D(_BumpMap, IN.uv_BaseColorMap));
            
            
            //Forward specific lighting code
            float3 lightDirection = _WorldSpaceLightPos0.xyz;
            fixed3 lightColor = _LightColor0;
            
            //SSS
            float vDirdotlDir = dot(IN.WorldSpaceViewDirection, -lightDirection);

            float3x3 transposeTangent = transpose(float3x3(IN.WorldSpaceTangent, IN.WorldSpaceBiTangent, IN.WorldSpaceNormal));
            float3 worldSpaceDetailNormal = normalize(mul(normal, transposeTangent).xyz);
                        
            float sssFactor = dot(IN.WorldSpaceViewDirection, -lightDirection) * abs(dot(lightDirection, worldSpaceDetailNormal));
            float factorA = saturate((sssFactor - 0.95)*20); //Remap 0.95-1 to 0-1
            float factorB = saturate((sssFactor + 1.5)*0.4); //Remap -1.5-1 to 0-1
            factorB = pow(factorB, 5);
            sssFactor = max(max(factorA, factorB), 0.05);
            fixed3 sssTint = _ThicknessRemap * sssFactor;
            
            float mappedThickness = 1 - tex2D(_ThicknessMap, IN.uv_BaseColorMap).r;
            sssTint *= mappedThickness;
            
            half4 mask = tex2D(_MaskMap, IN.uv_BaseColorMap);
            
            o.Emission = sssTint; //This value is multiplied by lightColor in custom lighting
            o.Metallic = mask.r;
            o.Smoothness = mask.a * _Smoothness;
            o.Albedo =  colorMap.rgb * _Tint.rgb;
            o.Occlusion = max(1 - _AO, mask.g);
            o.Normal = normal * IN.IsFacing;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
