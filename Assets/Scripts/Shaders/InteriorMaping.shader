Shader "Custom/InteriorMaping"
{
    Properties
    {
        [MainTexture] _BaseMap("Base Texture", 2D) = "white" {}
        _BoxDepth("Box Depth", Range(0, 10)) = 1.0
        _BoxWidth("Box Side Length ", Range(0, 10)) = 1.0
    }

    SubShader
    {
        Tags { "RenderType" = "Opaque" "RenderPipeline" = "UniversalPipeline" }

        Pass
        {
            Cull Off

            HLSLPROGRAM

            #pragma vertex vert
            #pragma fragment frag

            #include "Packages/com.unity.render-pipelines.universal/ShaderLibrary/Core.hlsl"

            struct Attributes
            {
                float4 positionOS : POSITION;
                float2 uv : TEXCOORD0;
            };

            struct Varyings
            {
                float4 positionHCS : SV_POSITION;
                float3 positionOS : TEXCOORD0;
            };

            TEXTURE2D(_BaseMap);
            SAMPLER(sampler_BaseMap);

            CBUFFER_START(UnityPerMaterial)
                half4 _BaseColor;
                float _BoxDepth;
                float _BoxWidth;
                float4 _BaseMap_ST;
            CBUFFER_END

            Varyings vert(Attributes IN)
            {
                Varyings OUT;
                OUT.positionHCS = TransformObjectToHClip(IN.positionOS.xyz);
                OUT.positionOS = IN.positionOS.xyz;
                return OUT;
            }

            half4 frag(Varyings IN) : SV_Target
            {
                clip(-(pow(IN.positionOS.x, 2.0) + pow(IN.positionOS.z, 2.0)) + 23);


                float3 viewRay = normalize(IN.positionOS - TransformWorldToObject(_WorldSpaceCameraPos));
                
                float distanceToWall = min(
                    abs(_BoxDepth / viewRay.y),
                    min(
                        ((viewRay.x < 0? -1: 1) * _BoxWidth / 2 - IN.positionOS.x) / viewRay.x,
                        ((viewRay.z < 0? -1: 1) * _BoxWidth / 2 - IN.positionOS.z) / viewRay.z
                    )
                );

                float3 plotPos = viewRay * distanceToWall + float3(IN.positionOS.x, 0.0, IN.positionOS.z);

                return SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, (plotPos.xz + 5) / 10);
            }
            ENDHLSL
        }
    }
}
