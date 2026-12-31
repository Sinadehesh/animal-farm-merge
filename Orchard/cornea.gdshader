shader_type spatial;
render_mode unshaded, cull_disabled;
// Eyelid coordinates are written by the Blender workshop. The iris is
// independent of the eyelid scale. Only the part between the lids shows.
uniform vec3 opening=vec3(0.,0.,1.);
uniform float dusk;
uniform float rain;
varying vec3 tint;
void vertex(){
    tint=pow(max(COLOR.rgb,vec3(.00016)),vec3(.45455));
}
void fragment(){
    vec2 p=UV+opening.xy;
    float lid=max(.04,opening.z);
    float v=(p.y+.126*(1.-lid))/(lid*(1.-.125*p.x*p.x));
    if (p.x*p.x+v*v>.992) discard;
    vec3 n=normalize(NORMAL);
    float shine=pow(max(.0,dot(n,normalize(vec3(-.26,.4,1.)))),22.);
    vec3 eye=tint*(1.025-.312*smoothstep(.35,1.,v));
    float light=smoothstep(.756,.98,tint.r);
    eye+=vec3(.078,.106,.144)*shine+vec3(.059,.104,.179)*pow(max(0.,-v),2.);
    eye=mix(eye,vec3(1.,.992,.957),light);
    ALBEDO=eye*mix(vec3(1.),vec3(.72,.807,.973),dusk*dusk)*(1.-rain*.07);
}
