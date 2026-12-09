cbuffer PixelShaderConstants : register( b0 )
{
	float Darken : packoffset( c0.x );
	float Multiply : packoffset( c1.x );
	float SunSize_C : packoffset( c2.x );
	float SunX : packoffset( c3.x );
	float SunY : packoffset( c4.x );
};

Texture2D<float4> FullScreen : register( t0 );
SamplerState FullScreenSampler : register( s0 );

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
};

float4 main( const PS_INPUT i ) : SV_Target0
{
	const float2 vSun = float2( SunX, SunY );
	const float2 vDelta = i.vTexCoord - vSun;
	const float flDistance = length( vDelta );
	const float2 vStep = ( vDelta / flDistance ) * min( SunSize_C, flDistance );
	const float flFade = 1.0f - flDistance;

	float4 vColor = FullScreen.Sample( FullScreenSampler, i.vTexCoord );
	[unroll]
	for ( int nTap = 0; nTap < 8; ++nTap )
	{
		const float4 vSample = FullScreen.Sample( FullScreenSampler, vSun + vStep * ( nTap * 0.125f ) );
		vColor += clamp( vSample - Darken, 0.0f, 10.0f ) * flFade * Multiply;
	}
	return vColor;
}
