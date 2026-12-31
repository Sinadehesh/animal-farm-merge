shader_type canvas_item;
render_mode blend_premul_alpha;
uniform vec4 left_boot;
uniform vec4 right_boot;
float ground(vec2 pos,vec4 foot) {
    vec2 d=(pos-foot.xy)/vec2(foot.z,.011);
    return foot.w*exp(-dot(d,d)*1.48);
}
void fragment() {
    vec4 actor=texture(TEXTURE,UV);
    float shadow=ground(UV,left_boot)+ground(UV,right_boot);
    float ink=clamp(shadow,0.,.61)*(1.-actor.a);
    COLOR=actor+vec4(vec3(.157,.088,.054)*ink,ink);
}
