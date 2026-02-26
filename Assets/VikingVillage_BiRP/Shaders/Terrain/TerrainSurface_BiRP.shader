Shader "Custom/TerrainSurface_BiRP"
{
    Properties
    {
        _Color ("Color", Color) = (1,1,1,1)
        _Albedo1 ("Albedo1", 2D) = "white" {}
        _Normal1 ("Normal1", 2D) = "bump" {}
        _Smoothness1 ("Smoothness1", 2D) = "black" {}
        
        _Albedo2 ("Albedo2", 2D) = "white" {}
        _Normal2 ("Normal2", 2D) = "bump" {}
        _Smoothness2 ("Smoothness2", 2D) = "black" {}
        
        _Mask ("Mask", 2D) = "white" {}
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        LOD 200

        CGPROGRAM
        // Physically based Standard lighting model, and enable shadows on all light types
        #pragma surface surf Standard fullforwardshadows

        // Use shader model 3.0 target, to get nicer looking lighting
        #pragma target 3.0

        sampler2D _Albedo1;
        sampler2D _Normal1;
        sampler2D _Smoothness1;
        
        sampler2D _Albedo2;
        sampler2D _Normal2;
        sampler2D _Smoothness2;
        
        sampler2D _Mask;

        struct Input
        {
            float2 uv_Albedo1;
            float2 uv_Albedo2;
            float2 uv_Mask;
        };
        fixed4 _Color;

        // Add instancing support for this shader. You need to check 'Enable Instancing' on materials that use the shader.
        // See https://docs.unity3d.com/Manual/GPUInstancing.html for more information about instancing.
        // #pragma instancing_options assumeuniformscaling
        UNITY_INSTANCING_BUFFER_START(Props)
            // put more per-instance properties here
        UNITY_INSTANCING_BUFFER_END(Props)

        void surf (Input IN, inout SurfaceOutputStandard o)
        {
            // Albedo comes from a texture tinted by color
            fixed4 color = tex2D (_Albedo1, IN.uv_Albedo1);
            fixed3 normal = UnpackNormal (tex2D (_Normal1, IN.uv_Albedo1));
            fixed4 sm = tex2D(_Smoothness1, IN.uv_Albedo1);
            half mask = tex2D(_Mask, IN.uv_Mask).a;
            
            color = lerp(color, tex2D(_Albedo2, IN.uv_Albedo2), mask);
            normal = normalize(lerp(normal, UnpackNormal (tex2D (_Normal2, IN.uv_Albedo2)), mask));
            sm = lerp(sm, tex2D(_Smoothness2, IN.uv_Albedo1), mask);
            
            half smoothness = sm.a;
            half metallic = sm.r;
                        
            o.Albedo = color.rgb;
            o.Normal = normal;
            o.Metallic = metallic;
            o.Smoothness = smoothness;
        }
        ENDCG
    }
    FallBack "Diffuse"
}
