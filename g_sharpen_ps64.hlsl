cbuffer PixelShaderConstants : register( b0 )
{
	float Contrast : packoffset( c0.x );
	float Distance : packoffset( c1.x );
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
	const float4 vCenter = FullScreen.Sample( FullScreenSampler, i.vTexCoord );
	const float4 vForward = FullScreen.Sample( FullScreenSampler, i.vTexCoord + Distance );
	const float4 vBack = FullScreen.Sample( FullScreenSampler, i.vTexCoord - Distance );
	return vCenter + ( vForward - vBack ) * Contrast;
}
