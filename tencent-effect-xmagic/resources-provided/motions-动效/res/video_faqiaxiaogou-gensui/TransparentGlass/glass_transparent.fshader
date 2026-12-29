material {
    name : glass_transparent,
    requires : [ uv0, color ],
    shadingModel : lit,
    flipUV: false,
    shadowMultiplier : false,
    specularAntiAliasing : true,
    blending: fade,
    depthWrite: false,
    postLightingBlending: opaque,
    parameters : [
        {
            type : float4,
            name : baseColorFactor,
            ls_editor : {
              defaultValue:  [0.2549, 0.2784, 0.3137, 0.0900],
              uiType: "color",
              label:"颜色"
            }
        },
        {
            type: bool,
            name: AlbedoColorEnable,
            ls_editor : {
                defaultValue: false,
                label : "颜色纹理"
            }
        },
        {
            type : sampler2d,
            name : AlbedoTexture,
            ls_editor : {
              defaultValue: "",
              uiType: "file",
              showIfKey: "AlbedoColorEnable",
              label:"-贴图",
              fileType: ["ImageData", "PAGFileData", "RenderTarget", "EnvMap_KTX"]
            }
        },
        {
            type: bool,
            name: NormalTextureEnable,
            ls_editor:{
                defaultValue: false,
                label: "使用法线贴图"
            }
        },
        {
            type: float,
            name: NormalIntensity,
            ls_editor : {
                label:"法线强度",
                showIfKey:"NormalTextureEnable",
                defaultValue: 1.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
         },
        {
            type : sampler2d,
            name : NormalTexture,
            ls_editor : {
              defaultValue: "",
              uiType: "file",
              showIfKey: "NormalTextureEnable",
              label:"-贴图",
              fileType: ["ImageData", "PAGFileData", "RenderTarget", "EnvMap_KTX"]
            }
        },
        {
            type: float,
            name: Metallic,
            ls_editor : {
                label:"金属度",
                defaultValue: 0.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
         },
         {
            type: float,
            name: Roughness,
            ls_editor : {
                label:"粗糙度",
                defaultValue: 0.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
         },

        {
            type : sampler2d,
            name : RadianceTexture,
            ls_editor : {
              defaultValue: "",
              uiType: "file",
              label:"环境镜面反射贴图",
              fileType: ["ImageData", "PAGFileData", "RenderTarget", "EnvMap_KTX"]
            }
        },
        {
            type : sampler2d,
            name : FBOTexture,
            ls_editor : {
              defaultValue: "",
              uiType: "file",
              label:"FBO贴图",
              fileType: ["ImageData", "PAGFileData", "RenderTarget", "EnvMap_KTX"]
            }
        },
        {
            type: float,
            name: IBLRotation,
            ls_editor : {
                label:"环境旋转角度",
                defaultValue: 0.2,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
         },
         {
            type: float,
            name: IBLExposure,
            ls_editor : {
                label:"环境曝光强度",
                defaultValue: 1.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
         },
         {
            type: float,
            name: ReflectionLimit,
            ls_editor : {
                label:"反射强度",
                defaultValue: 5.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 10
            }
         },
        {
            type:bool,
            name : vertexAnimation,
            ls_editor : {
                defaultValue: false,
                label: "顶点动画"
            }
        },
        { 
            type : float, 
            name :  AnimationSpeed,
            ls_editor : {
                label:"顶点频率",
                showIfKey: "vertexAnimation",
                defaultValue: 1.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 20
            }
        },
        { 
            type : float, 
            name :  AnimationAmplitude,
            ls_editor : {
                label:"动画振幅",
                showIfKey: "vertexAnimation",
                defaultValue: 0.05,
                numberStep: 0.001,
                numberRangeFrom: 0, 
                numberRangeTo: 0.3
            }
        },
        { 
            type : float, 
            name :  AnimationFrequency,
            ls_editor : {
                label:"动画频率",
                showIfKey: "vertexAnimation",
                defaultValue: 5.0,
                numberStep: 0.001,
                numberRangeFrom: 0,
                numberRangeTo: 10
            }
        },
        {
            type: bool,
            name: emissiveEnable,
            ls_editor:{
                defaultValue: false,
                label: "使用自发光"
            }
        },
        {
            type : float4,
            name : EmissiveColor,
            ls_editor : {
              defaultValue: [1.0,1.0,1.0,1.0],
              showIfKey:"emissiveEnable",
              uiType: "color",
              label:"自发光颜色"
            }
        },
        {
            type : sampler2d,
            name : EmissiveTexture,
            ls_editor : {
              defaultValue: "",
              uiType: "file",
              showIfKey: "emissiveEnable",
              label:"自发光贴图",
              fileType: ["ImageData", "PAGFileData", "RenderTarget", "EnvMap_KTX"]
            }
        },
        { 
            type : float, 
            name :  EmissiveIntensity,
            ls_editor : {
                label:"自发光强度",
                showIfKey: "emissiveEnable",
                defaultValue: 1.0,
                numberStep: 0.1,
                numberRangeFrom: 0,
                numberRangeTo: 10
            }
        },
        {
            type: bool,
            name: RimLightEnable,
            ls_editor:{
                defaultValue: false,
                label: "使用边缘光"
            }
        },
        {
            type : float4,
            name : RimColor,
            ls_editor : {
              defaultValue: [0.666666,0.98823,0.24706,1.0],
              uiType: "color",
              showIfKey:"RimLightEnable",
              label:"边缘颜色"
            }
        },
        { 
            type : float, 
            name :  RimFallOff,
            ls_editor : {
                label:"边缘光范围",
                showIfKey: "RimLightEnable",
                defaultValue: 10.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 10
            }
        },
        {
            type: bool,
            name: IridescenceEnable,
            ls_editor:{
                defaultValue: false,
                label: "使用彩虹色"
            }
        },
        { 
            type : float, 
            name :  IridescenceIntensity,
            ls_editor : {
                label:"彩虹色强度",
                showIfKey: "IridescenceEnable",
                defaultValue: 0.1,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
        },
        { 
            type : float, 
            name :  IridescenceFalloff,
            ls_editor : {
                label:"彩虹色衰减",
                showIfKey: "IridescenceEnable",
                defaultValue: 0.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 5
            }
        },
        { 
            type : float, 
            name :  IridescenceSaturation,
            ls_editor : {
                label:"彩虹色饱和度",
                showIfKey: "IridescenceEnable",
                defaultValue: 1.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
        },
        {
            type: bool,
            name: refractionEnabled,
            ls_editor:{
                label: "启用折射",
                defaultValue:true
            }
         },
         {
            type: float,
            name: EdgeThickness,
            ls_editor : {
                label:"边缘厚度",
                showIfKey: "refractionEnabled",
                defaultValue: 0.1,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 1
            }
         },
         {
            type: float,
            name: ChromaticAberration,
            ls_editor : {
                label:"色相差",
                showIfKey: "refractionEnabled",
                defaultValue: 0.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 50
            }
         },
         {
            type: float,
            name: RefractionOffset,
            ls_editor : {
                label:"折射拉伸",
                showIfKey: "refractionEnabled",
                defaultValue: 0.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 100
            }
         },
         {
            type: float,
            name: RefractionIndex,
            ls_editor : {
                label:"折射指数",
                showIfKey: "refractionEnabled",
                defaultValue: 1.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 5
            }
         },
         {
            type: float,
            name: RefractionIntensityX,
            ls_editor : {
                label:"X轴折射强度",
                showIfKey: "refractionEnabled",
                defaultValue: -1.0,
                numberStep: 0.01,
                numberRangeFrom: -1000,
                numberRangeTo: 1000
            }
         },
         {
            type: float,
            name: RefractionIntensityY,
            ls_editor : {
                label:"Y轴折射强度",
                showIfKey: "refractionEnabled",
                defaultValue: -1.0,
                numberStep: 0.01,
                numberRangeFrom: -1000,
                numberRangeTo: 1000
            }
         },
         {
            type : float4,
            name : FresnelColor,
            ls_editor : {
              defaultValue: [0.35686,0.37647,0.40392,1.0],
              showIfKey:"refractionEnabled",
              uiType: "color",
              label:"菲涅尔颜色"
            }
        },
         {
            type: float,
            name: FresnelFalloff,
            ls_editor : {
                label:"菲涅尔衰减",
                showIfKey: "refractionEnabled",
                defaultValue: 4.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 50
            }
         },
         {
            type: float,
            name: FresnelIntensity,
            ls_editor : {
                label:"菲涅尔强度", 
                showIfKey: "refractionEnabled",
                defaultValue: 3.8,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 5
            }
         },
         {
            type: bool,
            name: blurEnable,
            ls_editor:{
                label:"模糊开启",
                showIfKey:"refractionEnabled",
                defaultValue: false
            }
         },
         {
            type: float,
            name: BlurRadius,
            ls_editor : {
                label:"模糊强度",
                showIfKey: "blurEnable",
                defaultValue: 0.0,
                numberStep: 0.01,
                numberRangeFrom: 0,
                numberRangeTo: 5
            }
         },
         {
            type: bool,
            name: noiseEnable,
            ls_editor:{
                label:"噪波开启",
                showIfKey:"refractionEnabled",
                defaultValue: false
            }
         },
         {
            type : sampler2d,
            name : NoiseTexture,
            ls_editor : {
              defaultValue: "",
              showIfKey: "noiseEnable",
              uiType: "file",
              label:" 噪波贴图",
              fileType: ["ImageData", "PAGFileData", "RenderTarget", "EnvMap_KTX"]
            }
        }
    ]
}

vertex{
    float hash(float n) {
        return fract(sin(n) * 43758.5453);
    }
    float noise(in vec3 x) {
        vec3 p = floor(x);
        vec3 f = fract(x);

        f = f * f * (3.0 - 2.0 * f);
        float n = p.x + p.y * 57.0 + 113.0 * p.z;
        return mix(mix(mix(hash(n + 0.0), hash(n + 1.0), f.x), mix(hash(n + 57.0), hash(n + 58.0), f.x), f.y), mix(mix(hash(n + 113.0), hash(n + 114.0), f.x), mix(hash(n + 170.0), hash(n + 171.0), f.x), f.y), f.z);
    }
    vec3 noise3(vec3 x) {
        return vec3(noise(x + vec3(123.456, .567, .37)), noise(x + vec3(.11, 47.43, 19.17)), noise(x));
    }
    void materialVertex(inout MaterialVertexInputs material) {
        if(materialParams.vertexAnimation){
            float AnimationSpeed = materialParams.AnimationSpeed;
            float AnimationAmplitude = materialParams.AnimationAmplitude;
            float AnimationFrequency = materialParams.AnimationFrequency;
            vec3 attNormal = material.worldNormal;
            vec3 attPosition = material.worldPosition.xyz;
            vec4 Time = getUserTime();

            vec3 n = vec3(sin(AnimationSpeed * 5.0 * attPosition.x + Time.x * AnimationFrequency), sin(2.0 * AnimationSpeed * attPosition.y + Time.x * 0.6 * AnimationFrequency), cos(3.0 * AnimationSpeed * attPosition.z + Time.x * 0.4 * AnimationFrequency));
            vec3 position = (attPosition + AnimationAmplitude * noise3(n) * attNormal);
            material.worldPosition = vec4(position,1.0);
        }
    }
}

fragment {
    #define AE_SpotLightNum 0
    #define AE_DirLightNum 1
    #define AE_PointLightNum 0
    #define Refraction 1
    #define AE_FRAMEBUFFER_FETCH 1

    precision highp float;
    vec2 Flip_v(float flip, vec2 uv);
    vec3 Flip_v(float flip, vec3 uv);
    vec4 Flip_v(float flip, vec4 uv);
    const int MAX_NUM_DIR = 3;
    const int MAX_NUM_POINT = 2;
    const int MAX_NUM_SPOT = 2;

    const float AE_RoughnessExponentInv = 1.0 / 1.5;
    const float AE_MaxRoughnessMip = 6.0;
    const float MAX_MIP_BIAS = 13.0;
    //const float PI = 3.1415926535897932384626433832795;

 
    vec4 AlbedoColor;

    float Metallic;
    float Roughness;
    float IBLRotation;
    float IBLExposure;

    vec3 WorldSpaceCameraPos;
    vec4 time;
    vec3 varWorldPosition;
    vec3 varWorldNormal;
    vec2 varTexcoord0;
    vec2 varScreenCoord;
    vec3 varModelPos;

    float ReflectionLimit;

    float EdgeThickness;
    float ChromaticAberration;
    float FresnelFalloff;
    float FresnelIntensity;
    float RefractionIndex;
    vec4 ScreenParams;
    float RefractionIntensityX;
    float RefractionIntensityY;
    float BlurRadius;
    vec4 FresnelColor;
    float RefractionOffset;

    const int STANDARD_MODEL_ID = 0;  

    struct FSBuffer {
        vec3 world_position;
        vec3 world_normal;
        vec3 world_tangent;
        vec3 world_binormal;
        mat3 TBN;
        vec3 world_view;
        vec2 texcoord0;
        vec2 sreen_coord;
        float elapsed_time;
    };

    struct SurfaceProperties {
        int shading_model_id;
        vec3 baseColor;
        vec3 emissiveColor;
        float metallic;
        float roughness;
        float ao;
        vec3 normal;
        float translucency;
        float IBLExposure;
        float IBLRotation;
        vec4 custom1;
        vec4 custom2;
        vec4 custom3;
        vec4 custom4;
    };

    void SurfacePropertiesToDefault(inout SurfaceProperties S) {
        S.shading_model_id = STANDARD_MODEL_ID;
        S.baseColor = vec3(1.0);
        S.metallic = 0.5;
        S.roughness = 0.5;
        S.ao = 1.0;
        S.normal = vec3(0.0);
        S.translucency = 1.0;
        S.IBLExposure = 1.0;
        S.IBLRotation = 0.0;
        S.custom1 = vec4(1.0);
        S.custom2 = vec4(1.0);
        S.custom3 = vec4(1.0);
        S.custom4 = vec4(1.0);
    }

    struct LightProperties {
        int dir_light_num;
        float dir_light_enabled[MAX_NUM_DIR];
        vec3 dir_light_dir[MAX_NUM_DIR];
        vec3 dir_light_color[MAX_NUM_DIR];
        float dir_light_intensity[MAX_NUM_DIR];
        float dir_light_shadow_factor;

        int point_light_num;
        float point_light_enabled[MAX_NUM_POINT];
        vec3 point_light_pos[MAX_NUM_POINT];
        vec3 point_light_color[MAX_NUM_POINT];
        float point_light_intensity[MAX_NUM_POINT];
        float point_light_attenuation_rcp[MAX_NUM_POINT];

        int spot_light_num;
        float spot_light_enabled[MAX_NUM_SPOT];
        vec3 spot_light_dir[MAX_NUM_SPOT];
        vec3 spot_light_pos[MAX_NUM_SPOT];
        vec3 spot_light_color[MAX_NUM_SPOT];
        float spot_light_intensity[MAX_NUM_SPOT];
        float spot_light_inner_cos[MAX_NUM_SPOT];
        float spot_light_outer_cos[MAX_NUM_SPOT];
        float spot_light_attenuation_rcp[MAX_NUM_SPOT];
    };

    void LightPropertiesToDefault(inout LightProperties l) {
        l.dir_light_num = 0;
        l.dir_light_shadow_factor = 1.0;
        l.dir_light_enabled[0] = 0.0;
        l.dir_light_intensity[0] = 0.0;

        l.point_light_num = 0;

        l.spot_light_num = 0;
    }

    struct ShadingBuffer {
        int shading_model_id;
        vec3 pos;
        vec3 n;
        vec3 t;
        vec3 bn;
        vec3 v;
        vec3 l;
        vec3 r;
        vec3 diffuse;
        vec3 specular;
        float metallic;
        float roughness;
        vec4 custom1;
        vec4 custom2;
        vec4 custom3;
        vec4 custom4;
    };

    vec3 FresnelSchlick(float cosTheta, vec3 F0) {
        float b = 1.0 - cosTheta;
        float b2 = b * b;
        float b5 = b2 * b2 * b;
        return F0 + (vec3(1.0) - F0) * b5;
    }

    float Dggx(float NoH, float roughness) {
        float a = roughness * roughness;
        float a2 = a * a;
        float NoH2 = NoH * NoH;
        float b = NoH2 * (a2 - 1.0) + 1.0;
        float b2 = b * b;
        return a2 / b2;
    }

    float GggxSub(float NoV, float roughness) {
        float k = roughness + 1.0;
        k = k * k * 0.125;
        return NoV * (1.0 - k) + k;
    }

    float Gggx(float NoL, float NoV, float roughness) {
        float g2 = (GggxSub(NoL, roughness) * GggxSub(NoV, roughness));
        return 1.0 / g2;
    }

    vec3 StandardShading(vec3 N, vec3 V, vec3 L, vec3 diffuseColor, vec3 specularColor, float roughness) {
        vec3 H = normalize(L + V);
        vec3 F0 = specularColor;
        float R = max(roughness, 0.03);

        float NoL = clamp(dot(N, L), 0.0, 1.0);
        float NoV = clamp(dot(N, V), 0.0, 1.0);
        float NoH = clamp(dot(N, H), 0.0, 1.0);
        float VoH = clamp(dot(V, H), 0.0, 1.0);

        float D = Dggx(NoH, R);
        float Vis = Gggx(NoL, NoV, R) * 0.25 * NoL;
        vec3 F = FresnelSchlick(VoH, F0);

        vec3 diffuse = diffuseColor * NoL;

        vec3 specular = (D * Vis) * F;

        return diffuse + specular;
    }

    vec3 SurfaceShading(in ShadingBuffer sb) {
        if(sb.shading_model_id == STANDARD_MODEL_ID) {
            return StandardShading(sb.n, sb.v, sb.l, sb.diffuse, sb.specular, sb.roughness);
        }
    }

    vec3 DecodeRGBD(vec4 rgbd) {
        float a = 1.0 / (rgbd.a);
        return rgbd.rgb * a;
    }

    float Atan2(float x, float y) {
        float signx = x < 0.0 ? -1.0 : 1.0;
        return signx * acos(clamp(y / length(vec2(x, y)), -1.0, 1.0));
    }

    vec2 DirToPanoramicTexCoords(vec3 reflDir, float rotation) {
        vec2 uv;
        uv.x = Atan2(reflDir.x, -reflDir.z) - PI / 2.0;
        uv.y = acos(reflDir.y);
        uv = uv / vec2(2.0 * PI, PI);

        uv.x += rotation;
        uv.x = fract(uv.x + floor(uv.x) + 1.0);

        return uv;
    }

    vec2 PanoramicUvsForSampling(vec2 radianceCoords, float lod) {
        float factor = pow(2.0, lod);
        float factor2 = factor * 2.0;

        vec2 uv = radianceCoords;
        float tex_w = 512.0 / factor;
        float tex_h = 512.0 / factor2;

        uv.x = radianceCoords.x * (tex_w - 1.0) / (tex_w) + 0.5 / tex_w;
        uv.y = radianceCoords.y * (tex_h - 1.0) / (tex_h) + 0.5 / tex_h;

        if(abs(lod - 0.0) < 0.001)
            return vec2(uv.x, 2.0 / 3.0 * uv.y + 0.0 / 3.0);
        else if(abs(lod - 1.0) < 0.001)
            return vec2(uv.x / 2.0, 1.0 / 3.0 * uv.y + 2.0 / 3.0);
        else if(abs(lod - 2.0) < 0.001)
            return vec2(uv.x / 4.0 + 1.0 / 2.0, 1.0 / 6.0 * uv.y + 2.0 / 3.0);
        else if(abs(lod - 3.0) < 0.001)
            return vec2(uv.x / 8.0 + 3.0 / 4.0, 1.0 / 12.0 * uv.y + 2.0 / 3.0);
        else if(abs(lod - 4.0) < 0.001)
            return vec2(uv.x / 16.0 + 7.0 / 8.0, 1.0 / 24.0 * uv.y + 2.0 / 3.0);
        else if(abs(lod - 5.0) < 0.001)
            return vec2(uv.x / 32.0 + 15.0 / 16.0, 1.0 / 48.0 * uv.y + 2.0 / 3.0);
        else if(abs(lod - 6.0) < 0.001)
            return vec2(uv.x / 64.0 + 31.0 / 32.0, 1.0 / 96.0 * uv.y + 2.0 / 3.0);
        else if(abs(lod - 7.0) < 0.001)
            return vec2(uv.x / 128.0 + 63.0 / 64.0, 1.0 / 192.0 * uv.y + 2.0 / 3.0);

        return vec2(uv.x, 2.0 / 3.0 * uv.y + 0.0 / 3.0);
    }

    vec4 SampleRadianceTextureLod(vec2 uv, float lod) {
        vec4 spec = texture(materialParams_RadianceTexture, uv);
        vec4 diff = texture(materialParams_RadianceTexture,uv);
        return mix(spec, diff, lod / AE_MaxRoughnessMip);
    }

    vec3 SampleIrradiance(float IrradianceTexture_fLiP, sampler2D IrradianceTexture, vec3 N, float rotation) {
        vec2 uv = DirToPanoramicTexCoords(N, rotation);
        vec4 irradiance = texture(IrradianceTexture, uv);
        return DecodeRGBD(irradiance);
    }

    vec3 SampleRadiance(float RadianceTexture_fLiP, sampler2D RadianceTexture, vec3 R, float rotation, float lod) {
        vec2 uv = DirToPanoramicTexCoords(R, rotation);
        float lodFloor = floor(lod);
        float lodCeil = ceil(lod);
        float lodFrac = lod - lodFloor;

        vec2 uvFloor = PanoramicUvsForSampling(uv, lodFloor);
        vec4 texFloor = SampleRadianceTextureLod(uvFloor, lodFloor);
        vec2 uvCeil = PanoramicUvsForSampling(uv, lodCeil);
        vec4 texCeil = SampleRadianceTextureLod(uvCeil, lodCeil);

        vec4 radiance = mix(texFloor, texCeil, lodFrac);
        return DecodeRGBD(radiance);
    }

    vec3 IBL_EnvBRDFApprox(vec3 specularColor, float roughness, float NoV) {
        const vec4 c0 = vec4(-1.0, -0.0275, -0.572, 0.022);
        const vec4 c1 = vec4(1.0, 0.0425, 1.04, -0.04);
        vec4 r = roughness * c0 + c1;
        float a004 = min(r.x * r.x, exp2(-9.28 * NoV)) * r.x + r.y;
        vec2 AB = vec2(-1.04, 1.04) * a004 + r.zw;

        return max(specularColor * AB.x + AB.y, vec3(0.0));
    }

    vec3 GetSpecularDominantDir(vec3 N, vec3 R, float roughness) {
        float lerpFactor = roughness * roughness * roughness;
        return normalize(mix(R, N, lerpFactor));
    }

    vec3 Irradiance(vec3 baseColor, vec3 irradiance) {
        return baseColor * irradiance;
    }

    vec3 Radiance(vec3 radiance, vec3 N, vec3 V, vec3 specularColor, float roughness) {
        float NoV = dot(N, V);
        return radiance * IBL_EnvBRDFApprox(specularColor, roughness, abs(NoV));
    }

    float blendOverlay(float base, float blend) {
        return base < 0.5 ? (2.0 * base * blend) : (1.0 - 2.0 * (1.0 - base) * (1.0 - blend));
    }

    vec3 blendOverlay(vec3 base, vec3 blend) {
        return vec3(blendOverlay(base.r, blend.r), blendOverlay(base.g, blend.g), blendOverlay(base.b, blend.b));
    }

    vec3 blendOverlay(vec3 base, vec3 blend, float opacity) {
        return (blendOverlay(base, blend) * opacity + base * (1.0 - opacity));
    }

    vec3 IBLShading(in ShadingBuffer sb, in SurfaceProperties sp) {
        vec3 color = vec3(0.0);

        float mip = clamp(pow(sb.roughness, AE_RoughnessExponentInv), 0.0, 1.0) * AE_MaxRoughnessMip;
        vec3 R = GetSpecularDominantDir(sb.n, sb.r, sb.roughness);
        vec3 radiance = SampleRadiance(0.0, materialParams_RadianceTexture, R, sp.IBLRotation, mip);
        vec3 ambient = blendOverlay(sb.diffuse, clamp(radiance, 0.0, ReflectionLimit), 1.0);
        color += ambient;

        return color * sp.IBLExposure;
    }

    float GammaToLinear(float x) {
        return pow(x, 2.2);
    }

    vec3 GammaToLinear(vec3 color) {
        return vec3(GammaToLinear(color.r), GammaToLinear(color.g), GammaToLinear(color.b));
    }

    float LinearToGamma(float x) {

        return pow(x, 1.0/2.2);
    }
    vec3 LinearToGamma(vec3 color) {
        return vec3(LinearToGamma(color.r), LinearToGamma(color.g), LinearToGamma(color.b));
    }

    vec4 Texture2DScale(float sampler_fLiP, sampler2D sampler1, vec2 uv, float scale) {
        return texture(sampler1, Flip_v(sampler_fLiP, uv * scale));
    }

    vec3 SpecularColor(vec3 baseColor, float metallic) {
        return mix(vec3(0.04), baseColor * metallic, metallic);
    }

    vec3 BaseColor(vec3 baseColor, float metallic) {
        return mix(baseColor * (1.0 - metallic), vec3(0.0), metallic);
    }

    vec3 LinearToneMapping(vec3 x) {
        float a = 1.8;
        float b = 1.4;
        float c = 0.5;
        float d = 1.5;
        return (x * (a * x + b)) / min(vec3(1000.0), (x * (a * x + c) + d));
    }

    vec3 TransformTangentToWorld(mat3 TBN, vec3 v) {
        return normalize(TBN * v);
    }

    vec3 TransformTexTangentToWorld(mat3 TBN, vec3 v) {
        return TransformTangentToWorld(TBN, v * 2.0 - vec3(1.0));
    }

    vec3 TransformWorldToTangent(vec3 v, mat3 TBN) {
        return normalize(v * TBN);
    }

    vec3 RimColor(vec3 N, vec3 V, vec3 rimColor, float fallOff) {
        float revNoV = 1.0 - max(0.0, dot(N, V));
        vec3 rc = rimColor * pow(revNoV, fallOff);
        return rc;
    }

    vec3 NormalBlendLinear(vec3 n1, vec3 n2) {
        vec3 r = vec3(n1.rg + n2.rg, n1.b);
        return normalize(r);
    }

    vec2 RotateTexcoord(vec2 texcoord, vec2 pivot, float rotate) {
        vec2 pivotOffset = texcoord - pivot;
        float cosAngle = cos(rotate * 2.0 * PI);
        float sinAngle = sin(rotate * 2.0 * PI);
        mat2 rot = mat2(cosAngle, -sinAngle, sinAngle, cosAngle);
        return pivot + rot * pivotOffset;
    }

    vec3 IridescenceColor(vec3 N, vec3 V, float fresnel, float IridescenceIntensity, float saturation) {
        float camedge = dot(N, V);
        vec3 k = normalize(vec3(1.0, 1.0, 1.0));
        float t = camedge * 3.14 * 6.0;
        vec3 iridemix = vec3(1.0, 0.0, 0.0);
        vec3 clrmix = iridemix * cos(t) + cross(k, iridemix) * sin(t) + k * dot(k, iridemix) * (1.0 - cos(t));
        float mask = mix(1.0, 0.0, camedge);
        float fn = pow(mask, fresnel);
        vec3 cm = clrmix * IridescenceIntensity * fn;
        float ds = dot(cm, vec3(0.3, 0.59, 0.11));
        vec3 cms = mix(vec3(ds, ds, ds), cm, saturation);
        return cms;
    }

    vec2 Flip_v(float flip, vec2 uv) {
        if(flip > 0.5)
            uv.y = 1.0 - uv.y;
        return uv;
    }

    vec3 Flip_v(float flip, vec3 uv) {
        if(flip > 0.5)
            uv.y = 1.0 - uv.y;
        return uv;
    }
    vec4 Flip_v(float flip, vec4 uv) {
        if(flip > 0.5)
            uv.y = 1.0 - uv.y;
        return uv;
    }

    float rand(vec2 co) {
        return fract(sin(dot(co.xy, vec2(12.9898, 78.233))) * 43758.5453);
    }

    vec3 getFraneBufferColor(vec2 screenUVInverse, float edgeThickness, vec2 refractionUV) {
        float frameBufferColorR = texture(materialParams_FBOTexture, Flip_v(1.0, fract(screenUVInverse + refractionUV + edgeThickness)), Roughness).r;
        float frameBufferColorG = texture(materialParams_FBOTexture, Flip_v(1.0, fract(screenUVInverse + refractionUV)), Roughness).g;
        float frameBufferColorB = texture(materialParams_FBOTexture, Flip_v(1.0, fract(screenUVInverse + refractionUV - edgeThickness)), Roughness).b;
        vec3 color = (vec3(frameBufferColorR, frameBufferColorG, frameBufferColorB));
        return color;
    }

    vec4 getRefractionColor(vec3 cameraToPixel) {
        vec3 eyeVec = normalize(WorldSpaceCameraPos - varWorldPosition);
        float fresnel = dot(varWorldNormal, cameraToPixel);
        float thicknessMult = EdgeThickness * 100.0;
        float edgeThickness = thicknessMult * (pow(abs(1.0001 - fresnel), 6.0));
        float dis = length(WorldSpaceCameraPos.xyz - varWorldPosition);
        vec3 refractionVec = refract(eyeVec, varWorldNormal, RefractionIndex);
        refractionVec.xy = refractionVec.xy * clamp(edgeThickness, 0.0, 1.0);
        refractionVec.x *= RefractionIntensityX;
        refractionVec.y *= RefractionIntensityY;
        refractionVec.xy += varModelPos.xy * RefractionOffset;
        vec2 refractionUV = refractionVec.xy;
        refractionUV = mix(vec2(0.0), refractionUV, EdgeThickness);
        refractionUV /= dis;
        refractionUV = floor(refractionUV);
        refractionUV.y = 1.0 - refractionUV.y;
        float edgeThicknessSqr = edgeThickness * EdgeThickness * 0.001 * ChromaticAberration;
        vec2 screenUV = gl_FragCoord.xy / getResolution().xy;
        vec3 color = vec3(0.0, 0.0, 0.0);
        if(materialParams.blurEnable){
            vec2 tex_offset = BlurRadius / ScreenParams.xy * dis;
            color = vec3(0.0, 0.0, 0.0);
            for(int i = -1; i < 2; ++i) {
                for(int j = -1; j < 2; ++j) {
                    float jitter_x = rand(screenUV + vec2(float(i), float(j)));
                    float jitter_y = rand(screenUV + vec2(float(i) * 2.0, float(j) * 3.0));
                    color += getFraneBufferColor(screenUV + vec2(tex_offset.x * (float(i) + jitter_x - 0.5), tex_offset.y * (float(j) + jitter_y - 0.5)), edgeThicknessSqr, refractionUV);
                }
            }
            color /= 9.0;
        }else{
            color = getFraneBufferColor(screenUV, edgeThicknessSqr, refractionUV);
        }
        float noise = 1.0;
        if(materialParams.noiseEnable){
            noise = texture(materialParams_NoiseTexture, Flip_v(0.0, varTexcoord0)).x;
        }
        float fresnelBlend = clamp(1.0 / (FresnelIntensity * noise * pow(1.0 + fresnel, FresnelFalloff) + 0.0001), 0.0, 1.0);
        return vec4(mix(color, FresnelColor.xyz, fresnelBlend), 1.0);
    }

    void material(inout MaterialInputs material) {
        float2 uv = getUV0();
        prepareMaterial(material);
        AlbedoColor = materialParams.baseColorFactor;
        material.anisotropy = 0.0;

        Metallic = materialParams.Metallic;
        Roughness = materialParams.Roughness;
        IBLRotation = materialParams.IBLRotation;
        IBLExposure = materialParams.IBLExposure;
        ReflectionLimit = materialParams.ReflectionLimit;

        WorldSpaceCameraPos = getWorldCameraPosition();
        time = getUserTime();
        varWorldPosition = getWorldPosition();
        varWorldNormal = getWorldNormalVector();
        varTexcoord0 = uv;
        varScreenCoord = varWorldPosition.xy;
        varModelPos = varWorldPosition;


        FSBuffer FB;
        FB.world_position = varWorldPosition;
        FB.world_normal = normalize(varWorldNormal);
        FB.world_view = normalize(WorldSpaceCameraPos - varWorldPosition);

        FB.texcoord0 = varTexcoord0;
        FB.texcoord0.y = 1.0 - FB.texcoord0.y;
        FB.sreen_coord = varScreenCoord * 0.5 + vec2(0.5, 0.5);
        FB.elapsed_time = time.y;

        SurfaceProperties SP;
        SurfacePropertiesToDefault(SP);
        SP.shading_model_id = STANDARD_MODEL_ID;
        if(materialParams.AlbedoColorEnable){
            vec4 t_albedo = Texture2DScale(0.0, materialParams_AlbedoTexture, FB.texcoord0, 1.0);
            SP.baseColor = GammaToLinear(t_albedo.rgb) * AlbedoColor.rgb;
            SP.translucency = t_albedo.a * AlbedoColor.a;
        }else{
            SP.baseColor = AlbedoColor.rgb;
            SP.translucency = AlbedoColor.a;
        }
        if(materialParams.emissiveEnable){
            vec4 EmissiveColor = materialParams.EmissiveColor;
            float EmissiveIntensity = materialParams.EmissiveIntensity;
            vec4 t_emissive = Texture2DScale(0.0, materialParams_EmissiveTexture, FB.texcoord0, 1.0);
            SP.emissiveColor = GammaToLinear(t_emissive.rgb) * EmissiveColor.rgb * EmissiveIntensity;
        }
        SP.metallic = Metallic;
        SP.roughness = Roughness;
        SP.ao = 1.0;
        if(materialParams.NormalTextureEnable){
            float NormalIntensity = materialParams.NormalIntensity;
            FB.TBN = getWorldTangentFrame();
            vec4 t_normal = Texture2DScale(0.0, materialParams_NormalTexture, FB.texcoord0, 1.0);
            vec3 normal = TransformTexTangentToWorld(FB.TBN, t_normal.rgb);
            vec3 blendNormal = NormalBlendLinear(normal, normal);
            SP.normal = mix(normal, blendNormal, NormalIntensity - 1.0);
        }else{
            SP.normal = FB.world_normal;
        }

        SP.IBLRotation = IBLRotation;
        SP.IBLExposure = IBLExposure;

        ShadingBuffer SB;
        SB.shading_model_id = SP.shading_model_id;
        SB.pos = FB.world_position;
        SB.n = SP.normal;

        SB.v = FB.world_view;
        SB.r = reflect(-FB.world_view, SP.normal);
        SB.diffuse = BaseColor(SP.baseColor, SP.metallic) * SP.ao;
        SB.specular = SpecularColor(SP.baseColor, SP.metallic) * SP.ao;
        SB.metallic = SP.metallic;
        SB.roughness = SP.roughness;

        vec3 final_color = vec3(0.0);
        if(materialParams.emissiveEnable){
            final_color += SP.emissiveColor;
        }
        if(materialParams.RimLightEnable){
            vec4 RimColorV = materialParams.RimColor;
            float RimFallOff = materialParams.RimFallOff;
            final_color += RimColor(SB.n, SB.v, RimColorV.rgb, RimFallOff);
        }
        if(materialParams.IridescenceEnable){
            float IridescenceIntensity = materialParams.IridescenceIntensity;
            float IridescenceFallOff = materialParams.IridescenceFalloff;
            float IridescenceSaturation = materialParams.IridescenceSaturation;
            final_color += IridescenceColor(SB.n, SB.v, IridescenceFallOff, IridescenceIntensity, IridescenceSaturation);
        }
        
        final_color += IBLShading(SB, SP);

        final_color = LinearToneMapping(final_color);
        final_color = LinearToGamma(final_color);
        if(materialParams.refractionEnabled){
            EdgeThickness = materialParams.EdgeThickness;
            ChromaticAberration = materialParams.ChromaticAberration;
            FresnelFalloff = materialParams.FresnelFalloff;
            FresnelIntensity = materialParams.FresnelIntensity;
            RefractionIndex = materialParams.RefractionIndex;
            ScreenParams = getResolution();
            RefractionIntensityX = materialParams.RefractionIntensityX;
            RefractionIntensityY = materialParams.RefractionIntensityY;
            BlurRadius = materialParams.BlurRadius;
            FresnelColor = materialParams.FresnelColor;
            RefractionOffset = materialParams.RefractionOffset;
            material.postLightingColor = vec4(getRefractionColor(FB.world_view).xyz * (1.0 - SP.translucency) + final_color, 1.0);
        }else{
            vec3 framebuffer = texture(materialParams_FBOTexture, Flip_v(1.0,gl_FragCoord.xy / getResolution().xy)).rgb;
            material.postLightingColor = vec4(final_color + framebuffer * (1.0 - SP.translucency), 1.0);
        }
    }
}
