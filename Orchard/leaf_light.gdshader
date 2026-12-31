shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float dusk;
varying vec3 hue;
varying float level;
varying vec3 vn;
void vertex(){
    vn=normalize(MODELVIEW_NORMAL_MATRIX*NORMAL);
    hue=COLOR.rgb;
    level=(MODEL_MATRIX*vec4(VERTEX,1.)).y;
}
void fragment(){
    NORMAL=normalize(vn);
    float rim=1.-abs(dot(NORMAL,VIEW));
    ALBEDO=hue*(.72+.28*smoothstep(-.09,.49,level));
    ROUGHNESS=1.;
    EMISSION=hue*(.05+.12*rim*rim)*(1.-dusk*.84);
}
