material {
    name : simple_test,
    requires : [ uv0 ],
    shadingModel : unlit,
    blending : opaque,
    flipUV : false,
    parameters : [
        {
            type : sampler2d,
            name : baseColorMap,
            ls_editor : {
              defaultValue: "",
              uiType: "file",
              label:" - 贴图",
              fileType: ["ImageData", "PAGFileData", "RenderTarget", "EnvMap_KTX"]
            }
        }
    ]
}

fragment {
    float inverse_gammar(float s) {
        if (s <= 0.04045) {
            return s / 12.92;
        } else {
            return pow((s+0.055)/1.055, 2.4);
        }
    }

    float4 inverse_gammar_f4(float4 s) {
        return float4(
            inverse_gammar(s.r),
            inverse_gammar(s.g),
            inverse_gammar(s.b),
            s.a
        );
    }
    void material(inout MaterialInputs material) {
        prepareMaterial(material);
        float4 srcPos1 = getClipFromWorldMatrix() * vec4(getWorldPosition(), 1.0); 
        float2 srcPos = srcPos1.xy * (0.5 / srcPos1.w) + 0.5;  
        srcPos.y = 1.0 - srcPos.y;
        float4 cameraColor = texture(materialParams_baseColorMap,srcPos);
        material.baseColor = inverse_gammar_f4(cameraColor);
    }
}