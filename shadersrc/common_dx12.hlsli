#ifndef COMMON_DX12_HLSLI
#define COMMON_DX12_HLSLI

#define BUILD_GMOD
//#define BUILD_VERTEX_ANIMATION

#define MAX_HDR_OVERBRIGHT 16.0f
#define LINEAR_FOG_COLOR 29
#define TONE_MAPPING_SCALE_PSH_CONSTANT 30

cbuffer RootConstants : register( b3 )
{
	uint g_nVertexShaderBools;
	uint g_nLightCount;
	uint g_nAlphaFunc;
	float g_flAlphaRef;
};

#define OO_SQRT_3 0.57735025882720947f

static const float3 bumpBasis[3] =
{
	float3( 0.81649661064147949f, 0.0f, OO_SQRT_3 ),
	float3( -0.40824833512306213f, 0.70710676908493042f, OO_SQRT_3 ),
	float3( -0.40824821591377258f, -0.7071068286895752f, OO_SQRT_3 )
};

static const float3 bumpBasisTranspose[3] =
{
	float3( 0.81649661064147949f, -0.40824833512306213f, -0.40824833512306213f ),
	float3( 0.0f, 0.70710676908493042f, -0.7071068286895752f ),
	float3( OO_SQRT_3, OO_SQRT_3, OO_SQRT_3 )
};

float3 CalcReflectionVectorNormalized( float3 vNormal, float3 vEye )
{
	return 2.0f * ( dot( vNormal, vEye ) / dot( vNormal, vNormal ) ) * vNormal - vEye;
}

float3 CalcReflectionVectorUnnormalized( float3 vNormal, float3 vEye )
{
	return ( 2.0f * dot( vNormal, vEye ) ) * vNormal - dot( vNormal, vNormal ) * vEye;
}

float3 HuePreservingColorClamp( float3 vColor )
{
	const float flMaximum = max( max( vColor.x, vColor.y ), max( vColor.z, 1.0f ) );
	return vColor / flMaximum;
}

float3 HuePreservingColorClamp( float3 vColor, float flMaxValue )
{
	const float flMaximum = max( max( vColor.x, vColor.y ), max( vColor.z, flMaxValue ) );
	return vColor * ( flMaxValue / flMaximum );
}

#if AA_CLAMP
float2 ComputeLightmapCoordinates( float4 vLightmap1and2Coord, float2 vLightmap3Coord )
{
	return saturate( vLightmap1and2Coord.xy ) * vLightmap1and2Coord.wz * 0.99f + vLightmap3Coord;
}

void ComputeBumpedLightmapCoordinates( float4 vLightmap1and2Coord, float2 vLightmap3Coord, out float2 vBumpCoord1, out float2 vBumpCoord2, out float2 vBumpCoord3 )
{
	const float2 vBase = saturate( vLightmap1and2Coord.xy ) * vLightmap1and2Coord.wz * 0.99f + vLightmap3Coord;
	vBumpCoord1 = vBase + float2( vLightmap1and2Coord.z, 0.0f );
	vBumpCoord2 = vBase + 2.0f * float2( vLightmap1and2Coord.z, 0.0f );
	vBumpCoord3 = vBase + 3.0f * float2( vLightmap1and2Coord.z, 0.0f );
}
#else
float2 ComputeLightmapCoordinates( float4 vLightmap1and2Coord, float2 vLightmap3Coord )
{
	return vLightmap1and2Coord.xy;
}

void ComputeBumpedLightmapCoordinates( float4 vLightmap1and2Coord, float2 vLightmap3Coord, out float2 vBumpCoord1, out float2 vBumpCoord2, out float2 vBumpCoord3 )
{
	vBumpCoord1 = vLightmap1and2Coord.xy;
	vBumpCoord2 = vLightmap1and2Coord.wz;
	vBumpCoord3 = vLightmap3Coord.xy;
}
#endif

float3 mul3x3( float3 v, float3x3 m )
{
	return mul( v, m );
}

float3 mul4x3( float4 v, float4x3 m )
{
	return mul( v, m );
}

float3 DecompressHDR( float4 vInput )
{
	return vInput.rgb * vInput.a * MAX_HDR_OVERBRIGHT;
}

float4 CompressHDR( float3 vInput )
{
	const float flMin = min( min( vInput.r, vInput.g ), vInput.b );
	if ( flMin > 1.0f )
	{
		return float4( vInput * ( 1.0f / flMin ), min( flMin / MAX_HDR_OVERBRIGHT, 1.0f ) );
	}
	return float4( vInput, 0.0f );
}

float3 LinearToGamma( const float3 vLinear )
{
	return pow( vLinear, 1.0f / 2.2f );
}

float4 LinearToGamma( const float4 vLinear )
{
	return float4( pow( vLinear.xyz, 1.0f / 2.2f ), vLinear.w );
}

float LinearToGamma( const float flLinear )
{
	return pow( flLinear, 1.0f / 2.2f );
}

float3 GammaToLinear( const float3 vGamma )
{
	return pow( vGamma, 2.2f );
}

float4 GammaToLinear( const float4 vGamma )
{
	return float4( pow( vGamma.xyz, 2.2f ), vGamma.w );
}

float GammaToLinear( const float flGamma )
{
	return pow( flGamma, 2.2f );
}

float SrgbGammaToLinear( float flSrgbGammaValue )
{
	const float x = saturate( flSrgbGammaValue );
	return ( x <= 0.04045f ) ? ( x / 12.92f ) : pow( ( x + 0.055f ) / 1.055f, 2.4f );
}

float SrgbLinearToGamma( float flLinearValue )
{
	const float x = saturate( flLinearValue );
	return ( x <= 0.0031308f ) ? ( x * 12.92f ) : ( 1.055f * pow( x, 1.0f / 2.4f ) ) - 0.055f;
}

float3 Vec3WorldToTangent( float3 vWorldVector, float3 vWorldNormal, float3 vWorldTangent, float3 vWorldBinormal )
{
	return float3( dot( vWorldVector, vWorldTangent ), dot( vWorldVector, vWorldBinormal ), dot( vWorldVector, vWorldNormal ) );
}

float3 Vec3WorldToTangentNormalized( float3 vWorldVector, float3 vWorldNormal, float3 vWorldTangent, float3 vWorldBinormal )
{
	return normalize( Vec3WorldToTangent( vWorldVector, vWorldNormal, vWorldTangent, vWorldBinormal ) );
}

float3 Vec3TangentToWorld( float3 vTangentVector, float3 vWorldNormal, float3 vWorldTangent, float3 vWorldBinormal )
{
	return vTangentVector.x * vWorldTangent + vTangentVector.y * vWorldBinormal + vTangentVector.z * vWorldNormal;
}

float3 Vec3TangentToWorldNormalized( float3 vTangentVector, float3 vWorldNormal, float3 vWorldTangent, float3 vWorldBinormal )
{
	return normalize( Vec3TangentToWorld( vTangentVector, vWorldNormal, vWorldTangent, vWorldBinormal ) );
}

float CalcRadialFog_FixedFunction( float3 vWorldPos, float3 vEyePos, float flFogMaxDensity, float flFogEndOverRange, float flFogOORange )
{
	const float flDistance = distance( vEyePos, vWorldPos );
	return max( flFogMaxDensity, -flDistance * flFogOORange + flFogEndOverRange );
}

float CalcRadialFog_NonFixedFunction( float3 vWorldPos, float3 vEyePos, float flFogMaxDensity, float flFogEndOverRange, float flFogOORange )
{
	const float flDistance = distance( vEyePos, vWorldPos );
	return min( flFogMaxDensity, saturate( flDistance * flFogOORange - flFogEndOverRange ) );
}

#endif
