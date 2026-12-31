shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment(){
    vec2 p=2.0*UV-1.0;
    ALBEDO=vec3(.10,.047,.048);
    ALPHA=.37*pow(max(0.,1.0-dot(p,p)),2.);
}
