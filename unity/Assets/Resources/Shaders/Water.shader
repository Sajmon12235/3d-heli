Shader "HeliAttack/Water"
{
    Properties
    {
        _SpecColor ("Specular", Color) = (0.55,0.5,0.4,1)
        _Shininess ("Shininess", Range(0.03,1)) = 0.35
    }
    SubShader
    {
        Tags { "RenderType"="Opaque" }
        CGPROGRAM
        #pragma surface surf BlinnPhong vertex:vert noforwardadd
        #pragma target 3.0
        half _Shininess;
        struct Input { float4 color : COLOR; float3 worldPos; };
        void vert (inout appdata_full v)
        {
            float3 p = mul(unity_ObjectToWorld, v.vertex).xyz;
            float a = p.x * 0.35 + _Time.y * 1.3, b = p.z * 0.45 - _Time.y * 1.1, c = (p.x + p.z) * 0.8 + _Time.y * 2.0;
            v.vertex.y += sin(a) * 0.12 + sin(b) * 0.12 + sin(c) * 0.05;
            v.normal = normalize(float3(-(cos(a) * 0.12 + cos(c) * 0.10), 1, -(cos(b) * 0.14 + cos(c) * 0.10)));
        }
        void surf (Input IN, inout SurfaceOutput o)
        {
            half3 c = IN.color.rgb;
            #ifndef UNITY_COLORSPACE_GAMMA
            c = GammaToLinearSpace(c);
            #endif
            o.Albedo = c;
            o.Gloss = 0.7;
            o.Specular = _Shininess;
            o.Alpha = 1;
        }
        ENDCG
    }
    Fallback "Diffuse"
}
