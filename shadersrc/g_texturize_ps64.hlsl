cbuffer PixelShaderConstants : register( b0 )
{
	float scalex : packoffset( c0.x );
	float scaley : packoffset( c1.x );
};

Texture2D<float4> FullScreen : register( t0 );
SamplerState FullScreenSampler : register( s0 );
Texture2D<float4> SourceTexture : register( t1 );
SamplerState SourceTextureSampler : register( s1 );

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
};

float4 main( const PS_INPUT i ) : SV_Target0
{
	const float3 vColor = FullScreen.Sample( FullScreenSampler, i.vTexCoord ).rgb;
	const float flLevel = vColor.r + vColor.g + vColor.b;
	const float flRow = min( floor( flLevel * ( 8.0f / 3.0f ) ) * 0.125f, 0.875f );

	float2 vCoord;
	vCoord.x = fmod( i.vTexCoord.x * scalex, 1.0f );
	vCoord.y = fmod( i.vTexCoord.y * scaley * 8.0f, 1.0f ) * 0.125f + flRow;
	return float4( SourceTexture.Sample( SourceTextureSampler, vCoord ).rgb, 1.0f );
}
