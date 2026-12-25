shader_type spatial;
varying vec3 pt;
uniform vec3 high : source_color=vec3(.635,.81,.288);
uniform vec3 low : source_color=vec3(.29,.64,.27);
void vertex() {pt=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
uniform vec4 roads[16];
uniform int links;
uniform bool crossing;
void fragment(){
    vec2 p=pt.xz;
    float m=.54+.22*sin(p.x*1.8+p.y*.63)+.14*sin(p.y*2.25-p.x*.82)+.08*cos(4.0*p.y+sin(p.x*5.4));
    ALBEDO=mix(low,high,m);
    float width=12.;
    for (int i=0;i<links;i++){
        vec2 u=p-roads[i].xy;
        vec2 v=roads[i].zw-roads[i].xy;
        float dist=length(u-v*clamp(dot(u,v)/max(.001,dot(v,v)),0.,1.));
        width=min(width,dist+(i<7?.0:.26));
    }
    if (crossing && p.x>2.32 && p.x<6.08)width=12.;
    float a=smoothstep(.86,1.03,width+.076*sin(p.x*7.+cos(p.y*4.))+.043*cos(p.y*9.));
    ALBEDO=mix(vec3(.892,.692,.426)*(.94+.13*m),ALBEDO,a);
    ROUGHNESS=1.;
}
