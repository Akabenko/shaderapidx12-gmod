// STATIC: "SKY_LAYERS" "0..4"

cbuffer PixelShaderConstants : register( b0 )
{
	float3 g_EyePos : packoffset( c0 );
	float3 g_TopColor : packoffset( c1 );
	float3 g_BottomColor : packoffset( c2 );
	float g_FadeBias : packoffset( c3.x );
	float g_HDRScale : packoffset( c4.x );
	float3 g_SunNormal : packoffset( c5 );
	float3 g_DuskColor : packoffset( c6 );
	float g_DuskSize : packoffset( c7.x );
	float g_DuskPower : packoffset( c8.x );
	float3 g_SunColor : packoffset( c9 );
	float g_SunSize : packoffset( c10.x );
	float g_StarFade : packoffset( c11.x );
	float g_StarScale : packoffset( c12.x );
	float g_StarPos : packoffset( c13.x );
	float cLightScale : packoffset( c30.x );
};

#if SKY_LAYERS > 0
Texture2D<float4> StarTexture : register( t0 );
SamplerState StarSampler : register( s0 );
#endif

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float3 vWorldPos : TEXCOORD0;
};

float4 main( const PS_INPUT i ) : SV_Target0
{
	const float3 vDir = normalize( i.vWorldPos - g_EyePos );
	const float flSunLength = length( g_SunNormal );
	const float flSunDot = ( flSunLength - 0.001f >= 0.0f ) ? dot( g_SunNormal / flSunLength, vDir ) : 0.0f;
	const float flHorizon = 1.0f - abs( vDir.z );

	const float3 vGradient = lerp( g_BottomColor, g_TopColor, pow( abs( vDir.z ), g_FadeBias ) );

	const float flDuskBase = ( flHorizon * 8.0f + flSunDot ) * ( 1.0f / 9.0f );
	const float flDusk = pow( abs( flDuskBase ), 10.0f - 5.0f * g_DuskSize ) * g_DuskPower;
	float3 vSky = ( flDuskBase > 0.0f ) ? ( vGradient - 0.5f * flDusk * vGradient + g_DuskColor * flDusk ) : vGradient;

	if ( flSunDot > 0.0f && g_SunSize > 0.0f )
	{
		vSky += g_SunColor * pow( abs( flSunDot ), 1.0f / ( g_SunSize * 0.05f ) );
	}

	vSky *= g_HDRScale;

#if SKY_LAYERS > 0
	if ( vDir.z > 0.0f )
	{
		const float2 vStarUV = asin( vDir.xy ) + sin( vDir.xy ) * flHorizon;
		const float flU = vStarUV.x + g_StarPos;
		const float flStarFade = pow( abs( vDir.z ), 1.0f / g_StarFade );

		float3 vStars = StarTexture.Sample( StarSampler, float2( flU, vStarUV.y ) * g_StarScale ).rgb;
#if SKY_LAYERS > 1
		const float flU2 = flU - ( g_StarPos * 0.01f + 1.0f );
		vStars += StarTexture.Sample( StarSampler, float2( flU2, vStarUV.y ) * g_StarScale ).rgb * 0.5f;
#if SKY_LAYERS > 2
		const float flU3 = flU2 - ( g_StarPos * 0.02f + 1.0f );
		vStars += StarTexture.Sample( StarSampler, float2( flU3, vStarUV.y ) * g_StarScale ).rgb * 0.75f;
#endif
#endif
		vSky += vStars * flStarFade;
	}
#endif

	return float4( vSky * cLightScale, 1.0f );
}
