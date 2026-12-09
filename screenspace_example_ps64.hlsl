cbuffer PixelShaderConstants : register( b0 )
{
	float4 g_vConst0 : packoffset( c0 );
	float4 g_vConst1 : packoffset( c1 );
	float4 g_vConst2 : packoffset( c2 );
	float4 g_vConst3 : packoffset( c3 );
	float4 g_vTexelSize0 : packoffset( c4 );
	float4 g_vTexelSize1 : packoffset( c5 );
	float4 g_vTexelSize2 : packoffset( c6 );
	float4 g_vTexelSize3 : packoffset( c7 );
	float4 g_vEyePos : packoffset( c10 );
	row_major float4x4 g_mViewProj : packoffset( c11 );
	row_major float4x4 g_mInvViewProj : packoffset( c15 );
};

Texture2D<float4> g_BaseTexture : register( t0 );
Texture2D<float4> g_Texture1 : register( t1 );
Texture2D<float4> g_Texture2 : register( t2 );
Texture2D<float4> g_Texture3 : register( t3 );

SamplerState g_BaseTextureSampler : register( s0 );
SamplerState g_Texture1Sampler : register( s1 );
SamplerState g_Texture2Sampler : register( s2 );
SamplerState g_Texture3Sampler : register( s3 );

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
};

float4 main( const PS_INPUT i ) : SV_Target0
{
	return float4( g_BaseTexture.Sample( g_BaseTextureSampler, i.vTexCoord ).rgb, 1.0f );
}
