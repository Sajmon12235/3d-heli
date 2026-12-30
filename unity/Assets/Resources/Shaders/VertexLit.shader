// Kolory modeli są zapisane w wierzchołkach (sRGB), tekstur brak
Shader "HeliAttack/VertexLit"
{
    Properties
    {
        _Tint ("Tint", Color) = (1,1,1,1)
        _Flash ("Flash", Range(0,1)) = 0
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        Cull Off
        CGPROGRAM
        #pragma surface surf Lambert addshadow
        #pragma target 3.0
        fixed4 _Tint;
        half _Flash;
        struct Input { float4 color : COLOR; };
        void surf (Input IN, inout SurfaceOutput o)
        {
            half3 c = IN.color.rgb;
            #ifndef UNITY_COLORSPACE_GAMMA
            c = GammaToLinearSpace(c);
            #endif
            o.Albedo = c * _Tint.rgb;
            o.Emission = _Flash * half3(1, 0.85, 0.6);
            o.Alpha = 1;
        }
        ENDCG
    }
    Fallback "Diffuse"
}
