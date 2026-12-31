shader_type canvas_item;
uniform bool full_view = true;
void fragment() {
    vec2 p=UV*vec2(1.6,1.);
    float sun=length(p-vec2(1.006,.41));
    vec3 ivory=mix(vec3(1.,.968,.869),vec3(.895,.774,.614),smoothstep(.1,.94,sun));
    vec3 blue=mix(vec3(.103,.298,.288),vec3(.048,.173,.187),smoothstep(.12,.83,length(p-vec2(.302,.295))));
    float edge=.519+.018*sin(p.y*3.14159);
    float shadow=length((p-vec2(1.064,.832))*vec2(4.63,38.));
    if (full_view) ivory*=1.-.24*exp(-shadow*shadow*1.6);
    vec3 c=mix(blue,ivory,smoothstep(edge-.001,edge+.001,p.x));
    c=mix(c,vec3(.935,.723,.39),1.-smoothstep(.002,.0035,abs(p.x-edge+.009)));
    COLOR=vec4(c,1.);
}
