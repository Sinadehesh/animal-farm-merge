shader_type spatial;
render_mode unshaded;
uniform float time = 0.0;
uniform float night = 0.0;
uniform float silt = 0.0;
varying vec3 site;
void vertex() {site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=site.xz;
    float f=sin(p.x*3.1+sin(p.y*1.6-time)+time*.63)*.5+.5;
    float d=cos(p.y*5.0+time*1.3+sin(p.x*2.9+time));
    float foam=smoothstep(.88,.96,d)*smoothstep(.72,.94,f);
    float ray=sin(p.y*13.+time*3.+f*5.)*sin(p.x*2.+time);
    vec3 clear=mix(vec3(.016,.365,.50),vec3(.076,.77,.65),.23+f*.42+d*.08);
    vec3 base=mix(clear,vec3(.22,.32,.14),silt*.82);
    vec3 sun=base+vec3(.53,.71,.67)*(foam*.49+.45*smoothstep(.86,.99,ray));
    ALBEDO=mix(sun,sun*vec3(.19,.32,.57),night);
}
