cbuffer PixelShaderConstants : register( b0 )
{
	float RefractAmount : packoffset( c0.x );
};

Texture2D<float4> NormBuf : register( t0 );
SamplerState NormBufSampler : register( s0 );
Texture2D<float4> BackBuf : register( t1 );
SamplerState BackBufSampler : register( s1 );

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
};

float4 main( const PS_INPUT i ) : SV_Target0
{
	float2 vNormal = NormBuf.Sample( NormBufSampler, i.vTexCoord ).xy * 2.0f;
	vNormal += NormBuf.Sample( NormBufSampler, i.vTexCoord + 0.001f ).xy;
	vNormal += NormBuf.Sample( NormBufSampler, i.vTexCoord - 0.001f ).xy;
	vNormal += NormBuf.Sample( NormBufSampler, i.vTexCoord + float2( 0.001f, -0.001f ) ).xy;
	vNormal += NormBuf.Sample( NormBufSampler, i.vTexCoord + float2( -0.001f, 0.001f ) ).xy;
	vNormal = vNormal * ( 1.0f / 6.0f ) - ( 128.0f / 255.0f );
	return BackBuf.Sample( BackBufSampler, i.vTexCoord + vNormal * ( RefractAmount * 0.25f ) );
}
