shader_type canvas_item;
// Portrait medallion. The original source has square, opaque corners.
void fragment() {
    float r=distance(UV,vec2(.5));
    vec4 pic=texture(TEXTURE,UV);
    vec3 ring=mix(vec3(1.,.87,.52),vec3(.39,.21,.10),smoothstep(.451,.475,r));
    COLOR=vec4(mix(pic.rgb,ring,smoothstep(.401,.43,r)),1.-smoothstep(.467,.494,r));
}
