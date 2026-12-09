cbuffer PixelShaderConstants : register( b0 )
{
	float Threshold : packoffset( c2.x );
};

Texture2D<float4> ScreenSampler : register( t0 );
SamplerState ScreenSamplerState : register( s0 );

struct PS_INPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
};

static const float3 g_vLuminance = float3( 0.3f, 0.59f, 0.11f );
static const float g_flTexel = 1.0f / 640.0f;

float Luminance( float2 vTexCoord )
{
	return dot( ScreenSampler.Sample( ScreenSamplerState, vTexCoord ).rgb, g_vLuminance );
}

float4 main( const PS_INPUT i ) : SV_Target0
{
	const float2 t = i.vTexCoord;
	const float flTopLeft = Luminance( t + float2( -g_flTexel, -g_flTexel ) );
	const float flTop = Luminance( t + float2( 0.0f, -g_flTexel ) );
	const float flTopRight = Luminance( t + float2( g_flTexel, -g_flTexel ) );
	const float flLeft = Luminance( t + float2( -g_flTexel, 0.0f ) );
	const float flRight = Luminance( t + float2( g_flTexel, 0.0014f ) );
	const float flBottomLeft = Luminance( t + float2( -g_flTexel, g_flTexel ) );
	const float flBottom = Luminance( t + float2( 0.0f, g_flTexel ) );
	const float flBottomRight = Luminance( t + float2( g_flTexel, g_flTexel ) );

	const float flVertical = flTopLeft + 2.0f * flTop + flTopRight - flBottomLeft - 2.0f * flBottom - flBottomRight;
	const float flHorizontal = flTopRight + 2.0f * flRight + flBottomRight - flTopLeft - 2.0f * flLeft - flBottomLeft;
	const float flEdge = flHorizontal * flHorizontal + flVertical * flVertical;

	return ScreenSampler.Sample( ScreenSamplerState, t ) * ( flEdge >= Threshold ? 0.0f : 1.0f );
}
