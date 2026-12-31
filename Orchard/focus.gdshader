shader_type canvas_item;
render_mode unshaded;
uniform sampler2D view_tex : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform float softness = 2.62;
uniform float evening=0.;
void fragment() {
    vec2 p=SCREEN_UV;
    vec3 bg=textureLod(view_tex,p,softness).rgb;
    float d=distance((p-vec2(.5,.36))*vec2(1.13,1.),vec2(0.));
    float glow=1.-smoothstep(.0,.733,d);
    vec3 cool=mix(vec3(.045,.147,.152),vec3(.034,.079,.17),evening);
    bg=mix(cool,bg,.49+.35*glow);
    bg+=glow*vec3(.166,.107,.041)*(1.-evening*.67);
    bg*=.77+.23*glow;
    COLOR=vec4(bg,1.);
}
