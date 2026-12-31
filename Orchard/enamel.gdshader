shader_type spatial;
render_mode diffuse_lambert, cull_disabled;
uniform float dusk;
uniform float rain;
varying vec3 enamel;
varying vec3 p;
void vertex(){
    p=VERTEX;
    enamel=pow(max(COLOR.rgb,vec3(.001)),vec3(.449));
}
void fragment(){
    vec3 n=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
    float grain=sin(74.*p.y+31.*p.z+1.4*sin(8.*p.x+4.*p.z))*cos(p.x*3.2+p.z*39.);
    float brass=smoothstep(.22,.435,enamel.r-enamel.b)*smoothstep(.59,.85,enamel.r);
    float flame=smoothstep(.914,.99,enamel.r)*smoothstep(.82,.88,enamel.g)*(1.-smoothstep(.61,.67,enamel.b));
    ALBEDO=enamel*(.95+.061*n.y+.029*grain)*(1.-rain*.075);
    SPECULAR=.13+.33*brass+rain*.12;
    ROUGHNESS=.72-.27*brass-.162*rain;
    EMISSION=enamel*(.021+brass*.048+flame*dusk*.76);
}
