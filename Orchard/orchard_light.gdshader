shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx, cull_disabled;
uniform float dusk;
uniform float grain=0.;
varying vec3 pt;
varying vec3 local;
varying vec3 up;
varying vec3 tint;
void vertex(){
    pt=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
    local=VERTEX;
    up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
    tint=COLOR.rgb;
}
void fragment(){
    vec3 col=tint;
    vec3 wn=normalize(up);
    float gloss=smoothstep(.36,1.,wn.y);
    float air=smoothstep(-.86,.92,wn.y);
    float glow=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.)*smoothstep(.1,.8,wn.y);
    float contact=.79+.21*smoothstep(-.05,.51,pt.y);
    if(grain>0.){
        float band=local.x+local.z;
        float g=sin(38.*band+1.72*sin(local.y*8.6+band*14.8))+.53*cos(band*72.+.87*sin(local.y*10.));
        col*=1.+grain*(.018*g+.035*sin(band*32.));
    }
    col*=mix(vec3(.69,.74,.91),vec3(1.015,1.014,.966),air);
    ALBEDO=contact*col;
    ROUGHNESS=.72;
    SPECULAR=.21;
    EMISSION=(glow*.109+gloss*.019)*vec3(1.,.80,.49)*(1.-dusk*.82);
}
