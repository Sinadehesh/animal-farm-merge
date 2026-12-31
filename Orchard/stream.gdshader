shader_type spatial;
render_mode unshaded;
uniform float time;
uniform float night;
uniform float silt;
uniform float passage;
varying vec3 site;
void vertex(){site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=site.xz;
    float a=sin(4.1*p.y-1.6*time+.8*sin(p.x*3.3+time));
    float b=sin(9.3*p.y-1.54*time+1.6*cos(p.x*3.91+time*.56));
    float ripple=sin(p.x*6.6+time*.94+1.51*sin(p.y*1.83-time*.68));
    float z=p.y;
    float reach=smoothstep(1.13,3.8,abs(z-1.25));
    float bend=reach*(.52*sin(z*.812-.39)+.21*cos(z*1.04));
    float neck=reach*(.935+.193*cos(z*1.814));
    float pool=.454*smoothstep(1.1,2.4,z-1.25)*(1.-smoothstep(2.4,4.76,z-1.25));
    float shore=abs(p.x-4.2-bend)+neck-pool+.087*a+.07*ripple+.07*b;
    float wade=smoothstep(.67,1.7,shore);
    float arc=sin(3.92*p.y+.6*b+1.1*ripple-time);
    vec3 color=mix(vec3(.147,.369,.45),vec3(.278,.566,.573),.36+wade*.57+.11*a+.06*b);
    color=mix(color,vec3(.104,.241,.194),smoothstep(1.24,1.88,shore)*.74);
    float gleam=smoothstep(.83,.96,arc)*smoothstep(.28,.92,b)*smoothstep(.0,.7,ripple);
    color+=vec3(.29,.393,.354)*gleam;
    color+=.023*sin(14.*p.y-time*1.65+1.72*sin(p.x*3.8+time*.45)+ripple)*(.55+.45*a);
    float drift=sin(33.*p.y-time*4.+1.72*sin(p.x*6.1+time*.45)+ripple);
    color+=smoothstep(.78,.97,drift)*smoothstep(.68,.89,b)*.134;
    color*=.893+.107*sin(1.23*p.y+.28*ripple);
    color*=mix(.54+.46*smoothstep(.96,1.86,abs(p.y-.91+.057*b)),1.,1.-passage);
    color*=.933+.166*cos(.482*p.y+.311*ripple);
    color=mix(color,vec3(.38,.427,.23),silt);
    ALBEDO=mix(color,color*vec3(.191,.33,.567),night);
}
