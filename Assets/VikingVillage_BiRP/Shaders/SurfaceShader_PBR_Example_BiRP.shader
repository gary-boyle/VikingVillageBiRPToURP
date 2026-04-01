Shader "Custom/FresnelRimPBR_LightTint" {
    Properties {
        [Header(Base Maps)]
        _Color ("Color", Color) = (1,1,1,1)
        _MainTex ("Albedo (RGB)", 2D) = "white" {}
        _BumpMap ("Normal Map", 2D) = "bump" {}
        _BumpScale ("Normal Strength", Range(0, 2)) = 1.0
        
        [Header(Detail Maps)]
        _DetailAlbedoMap ("Detail Albedo", 2D) = "gray" {}
        _DetailAlbedoStrength ("Detail Albedo Strength", Range(0, 2)) = 1.0
        _DetailNormalMap ("Detail Normal Map", 2D) = "bump" {}
        _DetailNormalScale ("Detail Normal Strength", Range(0, 2)) = 1.0
        
        [Header(Metallic Workflow)]
        _MetallicGlossMap ("Metallic (R) Smoothness (A)", 2D) = "white" {}
        _Metallic ("Metallic", Range(0,1)) = 0.0
        _Glossiness ("Smoothness", Range(0,1)) = 0.5
        
        [Header(Occlusion)]
        _OcclusionMap ("Occlusion Map (R)", 2D) = "white" {}
        _OcclusionStrength ("Occlusion Strength", Range(0, 1)) = 1.0
        
        [Header(Emission)]
        _EmissionMap ("Emission Map", 2D) = "black" {}
        [HDR]_EmissionColor ("Emission Color", Color) = (0, 0, 0, 1)
        
        [Header(Rim Lighting)]
        [HDR]_RimColor ("Rim Color", Color) = (0, 0.5, 1, 1)
        _RimPower ("Rim Power", Range(0.1, 8.0)) = 3.0
        _RimIntensity ("Rim Intensity", Range(0, 5)) = 1.0
        _RimOcclusionPower ("Rim Occlusion Influence", Range(0, 2)) = 1.0
        _RimSmoothnessInfluence ("Rim Smoothness Influence", Range(0, 1)) = 0.5
    }
    
    SubShader {
        Tags { "RenderType"="Opaque" }
        
        CGPROGRAM
        #pragma surface surf Standard fullforwardshadows finalcolor:applyLightTint

        #pragma target 3.0
        
        sampler2D _MainTex;
        sampler2D _BumpMap;
        sampler2D _DetailAlbedoMap;
        sampler2D _DetailNormalMap;
        sampler2D _MetallicGlossMap;
        sampler2D _OcclusionMap;
        sampler2D _EmissionMap;
        
        struct Input {
            float2 uv_MainTex;
            float2 uv_DetailAlbedoMap;
            float3 viewDir;
            float3 worldNormal;
            INTERNAL_DATA
        };
        
        half _Glossiness;
        half _Metallic;
        half _BumpScale;
        fixed4 _Color;
        
        half _DetailAlbedoStrength;
        half _DetailNormalScale;
        
        fixed4 _LightTint;
        half _LightTintStrength;
        fixed4 _ShadowTint;
        half _ShadowTintStrength;
        
        half _OcclusionStrength;
        fixed4 _EmissionColor;
        
        fixed4 _RimColor;
        half _RimPower;
        half _RimIntensity;
        half _RimOcclusionPower;
        half _RimSmoothnessInfluence;
        
        float3 BlendNormals(float3 baseNormal, float3 detailNormal)
        {
            return normalize(float3(
                baseNormal.xy + detailNormal.xy,
                baseNormal.z * detailNormal.z
            ));
        }
        
        void surf(Input IN, inout SurfaceOutputStandard o) {
            // Base Albedo
            fixed4 albedo = tex2D(_MainTex, IN.uv_MainTex) * _Color;
            
            // Detail Albedo
            fixed4 detailAlbedo = tex2D(_DetailAlbedoMap, IN.uv_DetailAlbedoMap);
            detailAlbedo.rgb = (detailAlbedo.rgb - 0.5) * _DetailAlbedoStrength;
            albedo.rgb = albedo.rgb + albedo.rgb * detailAlbedo.rgb;
            
            o.Albedo = albedo.rgb;
            
            // Base Normal
            fixed3 baseNormal = UnpackNormal(tex2D(_BumpMap, IN.uv_MainTex));
            baseNormal.xy *= _BumpScale;
            
            // Detail Normal
            fixed3 detailNormal = UnpackNormal(tex2D(_DetailNormalMap, IN.uv_DetailAlbedoMap));
            detailNormal.xy *= _DetailNormalScale;
            
            // Blend Normals
            o.Normal = BlendNormals(baseNormal, detailNormal);
            
            // Metallic and Smoothness
            fixed4 metallicGloss = tex2D(_MetallicGlossMap, IN.uv_MainTex);
            o.Metallic = metallicGloss.r * _Metallic;
            o.Smoothness = metallicGloss.a * _Glossiness;
            
            // Occlusion
            fixed occlusion = tex2D(_OcclusionMap, IN.uv_MainTex).r;
            o.Occlusion = lerp(1.0, occlusion, _OcclusionStrength);
            
            // Emission Map
            fixed3 emission = tex2D(_EmissionMap, IN.uv_MainTex).rgb * _EmissionColor.rgb;
            
            // Rim Lighting
            half rimDot = 1.0 - saturate(dot(normalize(IN.viewDir), o.Normal));
            half rim = pow(rimDot, _RimPower);
            half rimOcclusionMask = pow(o.Occlusion, _RimOcclusionPower);
            half rimSmoothnessMask = lerp(1.0, o.Smoothness, _RimSmoothnessInfluence);
            
            half3 rimEmission = _RimColor.rgb * rim * _RimIntensity * rimOcclusionMask * rimSmoothnessMask;
            o.Emission = emission + rimEmission;

            o.Alpha = albedo.a;
        }
        
        // Final color modifier - tints lighting
        void applyLightTint(Input IN, SurfaceOutputStandard o, inout fixed4 color)
        {
            // Calculate luminance to separate lit and shadowed areas
            half luminance = dot(color.rgb, half3(0.2126, 0.7152, 0.0722));
            
            // Create masks for lit and shadowed areas
            half litMask = saturate(luminance * 2.0);
            half shadowMask = 1.0 - litMask;
            
            // Apply tints
            fixed3 tintedColor = color.rgb;
            
            // Tint lit areas
            tintedColor = lerp(tintedColor, tintedColor * _LightTint.rgb, _LightTintStrength * litMask);
            
            // Tint shadowed areas
            tintedColor = lerp(tintedColor, tintedColor * _ShadowTint.rgb, _ShadowTintStrength * shadowMask);
            
            color.rgb = tintedColor;
        }
        
        ENDCG
    }
    
    FallBack "Standard"
}
