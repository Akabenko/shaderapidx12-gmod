Texture2D<float4> RT : register( t0 );
SamplerState RTSampler : register( s0 );

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
};

float4 main( const PS_INPUT i ) : SV_Target0
{
	return RT.Sample( RTSampler, i.vTexCoord );
}
