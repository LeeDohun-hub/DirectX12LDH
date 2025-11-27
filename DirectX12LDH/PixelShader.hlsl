Texture2D<float4> tex : register(t0); //0번 슬롯에 지정된 텍스쳐
Texture2D<float4> sph : register(t1); //1번 슬롯에 지정된 텍스쳐
Texture2D<float4> spa : register(t2); //2번 슬롯에 지정된 텍스쳐(스피어맵)
Texture2D<float4> toon : register(t3); //3번 슬롯에 저장된 텍스쳐(툰)

SamplerState smp : register(s0); //0번 슬롯에 지정된 샘플러
SamplerState smpToon : register(s1); //1번 슬롯에 지정된 샘플러

//정수버퍼0
cbuffer SceneData : register(b0)
{
    matrix view; //뷰프로젝션 행렬
    matrix proj; //뷰프로젝션 행렬
    float3 eye; //시점
};
cbuffer Transform : register(b1)
{
    matrix world; //월드 변환 행렬

}
cbuffer Material : register(b2) //정수버퍼, //머터리얼용
{
    float4 diffuse; //디퓨즈 색
    float4 specular; //스페큘러
    float3 ambient; //앰비언트
}
struct Output
{
    float4 svpos : SV_POSITION;
    float4 pos : POSITION;
    float4 normal : NORMAL0;
    float4 vnormal : NORMAL1;
    float2 uv : TEXCOORD;
    float3 ray : VECTOR;
};

Output BasicVS(float4 pos : POSITION, float4 normal : NORMAL, float2 uv : TEXCOORD)
{
    BasicType output; //픽셀 세이더에 넘기는 수치
    pos = mul(world, pos);
    output.svpos = mul(mul(proj, view), pos); //세이더에서 열우선이므로 주의
    output.pos = mul(view, pos);
    //output.svpos = pos; 
    normal.w = 0; //여기가 중요 (평행이동성분을 무효화시킴)
    output.normal = mul(world, normal); //법선에도 월드변환을 시킴
    output.vnormal = mul(view, output.normal); //법선에도 월드변환을 시킴
    output.uv = uv;
    output.ray = normalize(pos.xyz - eye);
    return output;
}

float4 BasicPS(BasicType input) : SV_TARGET
{
    //빛의 향하는 벡터(평행광선)
    float3 light = normalize(float3(1, -1, 1));
    
    //라이트의 색깔 (1, 1, 1로 완전 흰색)
    float3 lightColor = float3(1, 1, 1);
    
    //float brightness = dot(-light, input.normal);
    //디퓨즈 계산
    float diffuseB = saturate(dot(-light, input.normal));
    float4 toonDif = toon.Sample(smp, float2(0, 1.0 - diffuseB));
    
    //빛의 반사 벡터
    float3 refLight = normalize(reflect(light, input.normal.xyz));
    float specularB = pow(saturate(dot(refLight, -input.ray)), specular.a);
    
    //스피어맵
    float2 sphereMapUV = input.vnormal.xy;
    sphereMapUV = (sphereMapUV + float2(1, -1) * float2(0.5, -0.5));
    
    float4 color = tex.Sample(smp, input.uv); //텍스쳐 칼라
    
    //return max(diffuseB //광도
    //* diffuse //디퓨즈색
    //* color //텍스쳐칼라
    //* sph.Sample(smp, sphereMapUV) //스피어맵(증산)
    //+ spa.Sample(smp, sphereMapUV) * color //스피어맵(가산)
    //+ float4(specularB * specular.rgb, 1) //스페큘러
    //, float4(ambient * color, 1)); //앰비언트
    // ------- 위에꺼 개 이상하게 나옴 아래꺼가 나음
    
    return float4(diffuseB, diffuseB, diffuseB, 1)
    * toonDif //광도 (툰)
    * diffuse //디퓨즈색
    * color //텍스쳐칼라
    * sph.Sample(smp, sphereMapUV) //스피어맵(증산)
    + saturate(spa.Sample(smp, sphereMapUV) //스피어맵(가산)
    + float4(specularB * specular.rgb, 1) //스페큘러
    + float4(color * ambient, 1)); //앰비언트
    //return float4(input.normal.xyz, 1);
}

