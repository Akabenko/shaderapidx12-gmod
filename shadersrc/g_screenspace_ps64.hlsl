// STATIC: "TEXTUREALPHA" "0..1"
// STATIC: "VERTEXALPHA" "0..1"
// STATIC: "BLUR" "0..1"

cbuffer PixelShaderConstants : register( b0 )
{
	float Alpha : packoffset( c0.x );
	float2 BlurCoord[8] : packoffset( c1 );
};

Texture2D<float4> Texture1 : register( t0 );
SamplerState Texture1Sampler : register( s0 );

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
	float4 vColor : COLOR0;
};

float4 main( const PS_INPUT i ) : SV_Target0
{
#if BLUR
	float4 vColor = Texture1.Sample( Texture1Sampler, i.vTexCoord );
	[unroll]
	for ( int nTap = 0; nTap < 8; ++nTap )
	{
		vColor += Texture1.Sample( Texture1Sampler, i.vTexCoord + BlurCoord[nTap] );
	}
	vColor *= ( 1.0f / 9.0f );
#else
	float4 vColor = Texture1.Sample( Texture1Sampler, i.vTexCoord );
#endif

	float flAlpha = Alpha;
#if TEXTUREALPHA
	flAlpha *= vColor.a;
#endif
#if VERTEXALPHA
	flAlpha *= i.vColor.a;
#endif
	return float4( vColor.rgb, flAlpha );
}
