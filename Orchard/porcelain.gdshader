shader_type spatial;
render_mode diffuse_lambert_wrap, specular_disabled;
uniform float dusk;
varying vec3 local;
varying vec3 tint;
void vertex(){
    local=VERTEX;
    tint=COLOR.rgb;
}
void fragment(){
    vec2 p=vec2(abs(local.x),local.y);
    float mask=smoothstep(.15,.295,local.z);
    float cheeks=1.-smoothstep(.2,1.1,length((p-vec2(.238,-.151))*vec2(8.,13.)));
    float brow=smoothstep(.079,.264,local.y);
    float eyes=1.-smoothstep(.71,1.23,length((p-vec2(.171,-.046))*vec2(8.,6.5)));
    vec3 c=mix(tint,tint*vec3(1.,.51,.59),mask*.65*cheeks);
    c*=1.-.195*brow-.12*eyes*mask;
    float freckles=distance(p,vec2(.229,-.142));
    freckles=min(freckles,distance(p,vec2(.204,-.166)));
    freckles=min(freckles,distance(p,vec2(.254,-.163)));
    ALBEDO=mix(c,c*vec3(.69,.447,.331),mask*(1.-smoothstep(.004,.012,freckles)));
    EMISSION=c*vec3(.128,.065,.044)*(1.-dusk*.813);
}
