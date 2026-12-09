#include "common_vs_dx12.hlsli"

struct VS_INPUT
{
	float3 vPos : POSITION;
};

struct VS_OUTPUT
{
	float4 vProjPos : SV_Position;
	float3 vWorldPos : TEXCOORD0;
	float4 vUserClipDistance0		: SV_ClipDistance0;
	float2 vUserClipDistance1		: SV_ClipDistance1;
};

VS_OUTPUT main( const VS_INPUT v )
{
	VS_OUTPUT o;
	o.vProjPos = mul( cViewProj, float4( v.vPos, 1.0f ) );
	o.vWorldPos = v.vPos;
	ComputeUserClipDistances( o.vProjPos, o.vUserClipDistance0, o.vUserClipDistance1 );

	return o;
}
