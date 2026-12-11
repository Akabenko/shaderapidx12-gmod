#ifndef COMMON_VS_DX12_HLSLI
#define COMMON_VS_DX12_HLSLI

#include "common_dx12.hlsli"

#ifndef VS_SHADER_SPECIFIC_CONSTANTS
#define VS_SHADER_SPECIFIC_CONSTANTS
#endif

cbuffer VertexShaderConstants : register( b0 )
{
	float4 cConstants1 : packoffset( c1 );
	float4 cEyePosWaterZ : packoffset( c2 );
	float4 cFlexScale : packoffset( c3 );
	row_major float4x4 cModelViewProj : packoffset( c4 );
	row_major float4x4 cViewProj : packoffset( c8 );
	float4 cModelViewProjZ : packoffset( c12 );
	float4 cViewProjZ : packoffset( c13 );
	float4 cFogParams : packoffset( c16 );
	row_major float4x4 cViewModel : packoffset( c17 );
	float4 cAmbientCubeX[2] : packoffset( c21 );
	float4 cAmbientCubeY[2] : packoffset( c23 );
	float4 cAmbientCubeZ[2] : packoffset( c25 );
	float4 cLightInfo[20] : packoffset( c27 );
	float4 cModulationColor : packoffset( c47 );
	float4 cUserClipPlanes[6] : packoffset( c226 );
	VS_SHADER_SPECIFIC_CONSTANTS
};

#define cEyePos cEyePosWaterZ.xyz

struct BoneMatrix_t
{
	float4 m_vRows[3];
};

StructuredBuffer<BoneMatrix_t> cModel : register( t0, space1 );
StructuredBuffer<uint> cInstanceColors : register( t1, space1 );

#define VS_BOOL_INSTANCE_COLORS 0x80000000u
#define INSTANCE_BONE_STRIDE 2

static uint g_nInstanceBone = 0;

void SetInstance( uint nInstance )
{
	g_nInstanceBone = nInstance * INSTANCE_BONE_STRIDE;
}

float3 InstanceStaticLight( float3 vStreamColor, uint nVertex )
{
	[branch] if ( g_nVertexShaderBools & VS_BOOL_INSTANCE_COLORS )
	{
		const uint nBase = ( uint )cModel[g_nInstanceBone + 1].m_vRows[0].x;
		const uint nColor = cInstanceColors[nBase + nVertex];
		return float3( ( nColor >> 16 ) & 0xFF, ( nColor >> 8 ) & 0xFF, nColor & 0xFF ) * ( 1.0f / 255.0f );
	}
	return vStreamColor;
}

float4 UnpackInstanceColor( uint nColor )
{
	return float4( ( nColor >> 16 ) & 0xFF, ( nColor >> 8 ) & 0xFF, nColor & 0xFF, nColor >> 24 ) * ( 1.0f / 255.0f );
}

void InstanceStaticLight3( inout float4 vLight0, inout float4 vLight1, inout float4 vLight2, uint nVertex )
{
	[branch] if ( g_nVertexShaderBools & VS_BOOL_INSTANCE_COLORS )
	{
		const uint nBase = ( uint )cModel[g_nInstanceBone + 1].m_vRows[0].x + nVertex * 3;
		vLight0 = UnpackInstanceColor( cInstanceColors[nBase] );
		vLight1 = UnpackInstanceColor( cInstanceColors[nBase + 1] );
		vLight2 = UnpackInstanceColor( cInstanceColors[nBase + 2] );
	}
}

float3 BoneTransformPosition( uint nBone, float3 vPosition )
{
	const BoneMatrix_t bone = cModel[nBone];
	const float4 vPos = float4( vPosition, 1.0f );
	return float3( dot( vPos, bone.m_vRows[0] ), dot( vPos, bone.m_vRows[1] ), dot( vPos, bone.m_vRows[2] ) );
}

float3 BoneTransformVector( uint nBone, float3 vVector )
{
	const BoneMatrix_t bone = cModel[nBone];
	return float3( dot( vVector, bone.m_vRows[0].xyz ), dot( vVector, bone.m_vRows[1].xyz ), dot( vVector, bone.m_vRows[2].xyz ) );
}

void ComputeUserClipDistances( float4 vProjPos, out float4 vClipDistance0, out float2 vClipDistance1 )
{
	vClipDistance0 = float4( dot( vProjPos, cUserClipPlanes[0] ), dot( vProjPos, cUserClipPlanes[1] ), dot( vProjPos, cUserClipPlanes[2] ), dot( vProjPos, cUserClipPlanes[3] ) );
	vClipDistance1 = float2( dot( vProjPos, cUserClipPlanes[4] ), dot( vProjPos, cUserClipPlanes[5] ) );
}

#define cOOGamma			cConstants1.x
#define cOverbright			2.0f
#define cOneThird			cConstants1.z
#define cOOOverbright		( 1.0f / 2.0f )

#define LIGHT_INFO_COLOR( _light )			cLightInfo[ ( _light ) * 5 + 0 ]
#define LIGHT_INFO_DIR( _light )			cLightInfo[ ( _light ) * 5 + 1 ]
#define LIGHT_INFO_POS( _light )			cLightInfo[ ( _light ) * 5 + 2 ]
#define LIGHT_INFO_SPOTPARAMS( _light )		cLightInfo[ ( _light ) * 5 + 3 ]
#define LIGHT_INFO_ATTEN( _light )			cLightInfo[ ( _light ) * 5 + 4 ]

//-----------------------------------------------------------------------------
// Method to apply morphs
//-----------------------------------------------------------------------------
bool ApplyMorph( float3 vPosFlex, inout float3 vPosition )
{
	// Flexes coming in from a separate stream
	float3 vPosDelta = vPosFlex.xyz * cFlexScale.x;
	vPosition.xyz += vPosDelta;
	return true;
}

bool ApplyMorph( float3 vPosFlex, float3 vNormalFlex, inout float3 vPosition, inout float3 vNormal )
{
	// Flexes coming in from a separate stream
	float3 vPosDelta = vPosFlex.xyz * cFlexScale.x;
	float3 vNormalDelta = vNormalFlex.xyz * cFlexScale.x;
	vPosition.xyz += vPosDelta;
	vNormal       += vNormalDelta;
	return true;
}

bool ApplyMorph( float3 vPosFlex, float3 vNormalFlex, inout float3 vPosition, inout float3 vNormal, inout float3 vTangent )
{
	// Flexes coming in from a separate stream
	float3 vPosDelta = vPosFlex.xyz * cFlexScale.x;
	float3 vNormalDelta = vNormalFlex.xyz * cFlexScale.x;
	vPosition.xyz += vPosDelta;
	vNormal       += vNormalDelta;
	vTangent.xyz  += vNormalDelta;
	return true;
}

bool ApplyMorph( float4 vPosFlex, float3 vNormalFlex, inout float3 vPosition, inout float3 vNormal, inout float3 vTangent, out float flWrinkle )
{
	// Flexes coming in from a separate stream
	float3 vPosDelta = vPosFlex.xyz * cFlexScale.x;
	float3 vNormalDelta = vNormalFlex.xyz * cFlexScale.x;
	flWrinkle = vPosFlex.w * cFlexScale.y;
	vPosition.xyz += vPosDelta;
	vNormal       += vNormalDelta;
	vTangent.xyz  += vNormalDelta;
	return true;
}

BoneMatrix_t BlendBoneMatrices( float2 boneWeights, uint4 boneIndices )
{
	const BoneMatrix_t mat1 = cModel[boneIndices.x];
	const BoneMatrix_t mat2 = cModel[boneIndices.y];
	const BoneMatrix_t mat3 = cModel[boneIndices.z];

	float3 weights;
	weights.xy = boneWeights.xy;
	weights.z = 1 - ( weights.x + weights.y );

	BoneMatrix_t blendMatrix;
	blendMatrix.m_vRows[0] = mat1.m_vRows[0] * weights.x + mat2.m_vRows[0] * weights.y + mat3.m_vRows[0] * weights.z;
	blendMatrix.m_vRows[1] = mat1.m_vRows[1] * weights.x + mat2.m_vRows[1] * weights.y + mat3.m_vRows[1] * weights.z;
	blendMatrix.m_vRows[2] = mat1.m_vRows[2] * weights.x + mat2.m_vRows[2] * weights.y + mat3.m_vRows[2] * weights.z;
	return blendMatrix;
}

float3 MatrixTransformPosition( BoneMatrix_t mat, float3 vPosition )
{
	const float4 vPos = float4( vPosition, 1.0f );
	return float3( dot( vPos, mat.m_vRows[0] ), dot( vPos, mat.m_vRows[1] ), dot( vPos, mat.m_vRows[2] ) );
}

float3 MatrixTransformVector( BoneMatrix_t mat, float3 vVector )
{
	return float3( dot( vVector, mat.m_vRows[0].xyz ), dot( vVector, mat.m_vRows[1].xyz ), dot( vVector, mat.m_vRows[2].xyz ) );
}

void SkinPosition( bool bSkinning, const float3 modelPos,
				   const float2 boneWeights, uint4 boneIndices,
				   out float3 worldPos )
{
	if ( !bSkinning )
	{
		worldPos = BoneTransformPosition( g_nInstanceBone, modelPos );
	}
	else // skinning - always three bones
	{
		const BoneMatrix_t blendMatrix = BlendBoneMatrices( boneWeights, boneIndices );
		worldPos = MatrixTransformPosition( blendMatrix, modelPos );
	}
}

void SkinPositionAndNormal( bool bSkinning, const float3 modelPos, const float3 modelNormal,
							const float2 boneWeights, uint4 boneIndices,
							out float3 worldPos, out float3 worldNormal )
{
	if ( !bSkinning )
	{
		worldPos = BoneTransformPosition( g_nInstanceBone, modelPos );
		worldNormal = BoneTransformVector( g_nInstanceBone, modelNormal );
	}
	else // skinning - always three bones
	{
		const BoneMatrix_t blendMatrix = BlendBoneMatrices( boneWeights, boneIndices );
		worldPos = MatrixTransformPosition( blendMatrix, modelPos );
		worldNormal = MatrixTransformVector( blendMatrix, modelNormal );
	}
}

void SkinPositionNormalAndTangentSpace(
							bool bSkinning,
							const float3 modelPos, const float3 modelNormal,
							const float4 modelTangentS,
							const float2 boneWeights, uint4 boneIndices,
							out float3 worldPos, out float3 worldNormal,
							out float3 worldTangentS, out float3 worldTangentT )
{
	if ( !bSkinning )
	{
		worldPos = BoneTransformPosition( g_nInstanceBone, modelPos );
		worldNormal = BoneTransformVector( g_nInstanceBone, modelNormal );
		worldTangentS = BoneTransformVector( g_nInstanceBone, modelTangentS.xyz );
	}
	else // skinning - always three bones
	{
		const BoneMatrix_t blendMatrix = BlendBoneMatrices( boneWeights, boneIndices );
		worldPos = MatrixTransformPosition( blendMatrix, modelPos );
		worldNormal = MatrixTransformVector( blendMatrix, modelNormal );
		worldTangentS = MatrixTransformVector( blendMatrix, modelTangentS.xyz );
	}
	worldTangentT = cross( worldNormal, worldTangentS ) * modelTangentS.w;
}

#ifdef BUILD_MOTION_BLUR
#define VS_BOOL_MOTION_BLUR_PREVIOUS 0x40000000u

float4 MotionBlurPreviousPosition( bool bSkinning, const float3 modelPos, const float2 boneWeights, uint4 boneIndices )
{
	float4 vPrevious = float4( 0.0f, 0.0f, 0.0f, 0.0f );
	[branch] if ( g_nVertexShaderBools & VS_BOOL_MOTION_BLUR_PREVIOUS )
	{
		const uint nBase = ( g_nVertexShaderBools >> 16 ) & 0xFFu;
		BoneMatrix_t blendMatrix = cModel[nBase];
		if ( bSkinning )
		{
			const BoneMatrix_t mat1 = cModel[nBase + boneIndices.x];
			const BoneMatrix_t mat2 = cModel[nBase + boneIndices.y];
			const BoneMatrix_t mat3 = cModel[nBase + boneIndices.z];

			float3 weights;
			weights.xy = boneWeights.xy;
			weights.z = 1 - ( weights.x + weights.y );

			blendMatrix.m_vRows[0] = mat1.m_vRows[0] * weights.x + mat2.m_vRows[0] * weights.y + mat3.m_vRows[0] * weights.z;
			blendMatrix.m_vRows[1] = mat1.m_vRows[1] * weights.x + mat2.m_vRows[1] * weights.y + mat3.m_vRows[1] * weights.z;
			blendMatrix.m_vRows[2] = mat1.m_vRows[2] * weights.x + mat2.m_vRows[2] * weights.y + mat3.m_vRows[2] * weights.z;
		}

		const float4 vWorld = float4( MatrixTransformPosition( blendMatrix, modelPos ), 1.0f );
		const BoneMatrix_t screen0 = cModel[2 * nBase];
		const BoneMatrix_t screen1 = cModel[2 * nBase + 1];
		vPrevious = float4( dot( vWorld, screen0.m_vRows[0] ), dot( vWorld, screen0.m_vRows[1] ), dot( vWorld, screen0.m_vRows[2] ), dot( vWorld, screen1.m_vRows[0] ) );
	}
	return vPrevious;
}
#endif

//-----------------------------------------------------------------------------
// Lighting helper functions
//-----------------------------------------------------------------------------

float3 AmbientLight( const float3 worldNormal )
{
	float3 nSquared = worldNormal * worldNormal;
	int3 isNegative = ( worldNormal < 0.0 );
	float3 linearColor;
	linearColor = nSquared.x * cAmbientCubeX[isNegative.x].xyz +
				  nSquared.y * cAmbientCubeY[isNegative.y].xyz +
				  nSquared.z * cAmbientCubeZ[isNegative.z].xyz;
	return linearColor;
}

// The following "internal" routines are called "privately" by other routines in this file which
// handle the particular flavor of vs20 control flow appropriate to the original caller
float VertexAttenInternal( const float3 worldPos, uint lightNum )
{
	float result = 0.0f;

	// Get light direction
	float3 lightDir = LIGHT_INFO_POS( lightNum ).xyz - worldPos;

	// Get light distance squared.
	float lightDistSquared = dot( lightDir, lightDir );

	// Get 1/lightDistance
	float ooLightDist = rsqrt( lightDistSquared );

	// Normalize light direction
	lightDir *= ooLightDist;

	float3 vDist;
	vDist.x = 1;
	vDist.y = lightDistSquared * ooLightDist;
	vDist.z = lightDistSquared;

	float flDistanceAtten = 1.0f / dot( LIGHT_INFO_ATTEN( lightNum ).xyz, vDist );

	// Spot attenuation
	float flCosTheta = dot( LIGHT_INFO_DIR( lightNum ).xyz, -lightDir );
	float flSpotAtten = ( flCosTheta - LIGHT_INFO_SPOTPARAMS( lightNum ).z ) * LIGHT_INFO_SPOTPARAMS( lightNum ).w;
	flSpotAtten = max( 0.0001f, flSpotAtten );
	flSpotAtten = pow( flSpotAtten, LIGHT_INFO_SPOTPARAMS( lightNum ).x );
	flSpotAtten = saturate( flSpotAtten );

	// Select between point and spot
	float flAtten = lerp( flDistanceAtten, flDistanceAtten * flSpotAtten, LIGHT_INFO_DIR( lightNum ).w );

	// Select between above and directional (no attenuation)
	result = lerp( flAtten, 1.0f, LIGHT_INFO_COLOR( lightNum ).w );

	return result;
}

float GetVertexAttenForLight( const float3 worldPos, uint lightNum )
{
	float result = 0.0f;

	if ( lightNum < g_nLightCount )
	{
		result = VertexAttenInternal( worldPos, lightNum );
	}

	return result;
}

float CosineTermInternal( const float3 worldPos, const float3 worldNormal, uint lightNum, bool bHalfLambert )
{
	// Calculate light direction assuming this is a point or spot
	float3 lightDir = normalize( LIGHT_INFO_POS( lightNum ).xyz - worldPos );

	// Select the above direction or the one in the structure, based upon light type
	lightDir = lerp( lightDir, -LIGHT_INFO_DIR( lightNum ).xyz, LIGHT_INFO_COLOR( lightNum ).w );

	// compute N dot L
	float NDotL = dot( worldNormal, lightDir );

	if ( !bHalfLambert )
	{
		NDotL = max( 0.0f, NDotL );
	}
	else	// Half-Lambert
	{
		NDotL = NDotL * 0.5 + 0.5;
		NDotL = NDotL * NDotL;
	}
	return NDotL;
}

float3 DoLightInternal( const float3 worldPos, const float3 worldNormal, uint lightNum, bool bHalfLambert )
{
	return LIGHT_INFO_COLOR( lightNum ).xyz *
		CosineTermInternal( worldPos, worldNormal, lightNum, bHalfLambert ) *
		VertexAttenInternal( worldPos, lightNum );
}

float3 DoLighting( const float3 worldPos, const float3 worldNormal,
				   const float3 staticLightingColor, const bool bStaticLight,
				   const bool bDynamicLight, bool bHalfLambert )
{
	float3 linearColor = float3( 0.0f, 0.0f, 0.0f );

	if( bStaticLight )			// Static light
	{
		float3 col = staticLightingColor * cOverbright;
		linearColor += GammaToLinear( col );
	}

	if( bDynamicLight )			// Dynamic light
	{
		[loop] for ( uint i = 0; i < g_nLightCount; i++ )
		{
			linearColor += DoLightInternal( worldPos, worldNormal, i, bHalfLambert );
		}
	}

	if( bDynamicLight )
	{
		linearColor += AmbientLight( worldNormal ); //ambient light is already remapped
	}

	return linearColor;
}
