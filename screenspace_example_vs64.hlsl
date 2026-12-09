cbuffer VertexShaderConstants : register( b0 )
{
    row_major float4x4 cViewProj : packoffset( c8 );
};

struct VS_INPUT
{
	float4 vPos : POSITION;
	float2 vTexCoord : TEXCOORD0;
};

struct VS_OUTPUT
{
	float4 vProjPos : SV_Position;
	float2 vTexCoord : TEXCOORD0;
};

VS_OUTPUT main( const VS_INPUT v )
{
	VS_OUTPUT o;
	float4 vProjPos = mul( cViewProj, v.vPos );
	o.vProjPos = vProjPos;
	o.vTexCoord = v.vTexCoord;
	return o;
}
