// 버텍스 셰이더에서 픽셀 셰이더로 전달되는 구조체

struct BasicType
{
    float4 svpos : SV_POSITION; // 시스템 위치 (클립 공간 좌표)
    float4 pos : POSITION; // 월드 공간 위치
    float4 normal : NORMAL0; // 월드 공간 법선 벡터
    float4 vnormal : NORMAL1; // 뷰 공간 법선 벡터
    float2 uv : TEXCOORD; // UV 좌표
    float3 ray : VECTOR; // 광선 벡터
};
