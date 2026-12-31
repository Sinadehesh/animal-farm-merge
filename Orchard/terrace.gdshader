shader_type spatial;
render_mode diffuse_lambert;
varying vec2 world;
uniform vec3 high : source_color=vec3(.65,.72,.28);
uniform vec3 low : source_color=vec3(.29,.42,.18);
uniform vec4 roads[16];
uniform int links;
uniform bool village;
uniform bool formal;
uniform bool timber;
uniform bool furrows;
uniform float rain;
void vertex(){ world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz; }
float hash(vec2 p){
    vec3 u=fract(vec3(p.xyx)*vec3(.109,.125,.116));
    u+=dot(u,u.yzx+31.14);
    return fract((u.x+u.y)*u.z);
}
float noise(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+vec2(1.)),f.x),f.y);
}
void fragment(){
    vec2 p=world;
    float n=noise(p*.46);
    float m=noise(p*2.15);
    float sand=noise(p*13.4);
    float grain=hash(floor(p*46.));
    float mottling=.52*n+.27*m+.21*sand;
    float shade=1.-.49*smoothstep(6.7,12.,length(p*vec2(.938,1.06))+.78*m);
    vec3 grass=mix(low,high,smoothstep(.12,.87,mottling))*(.92+.135*grain);
    float width=18.;float spur=18.;
    for(int i=0;i<links;i++){
        vec2 u=p-roads[i].xy,v=roads[i].zw-roads[i].xy;
        float dist=length(u-v*clamp(dot(u,v)/max(.001,dot(v,v)),0.,1.));
        if(i<7){width=min(width,dist);}else{spur=min(spur,dist);}
    }
    if(furrows){
        float row=.5+.5*sin(p.x*8.6+p.y*1.07);
        grass=mix(grass,mix(vec3(.34,.37,.148),vec3(.552,.516,.218),row)*(.82+.32*m),smoothstep(5.4,6.12,-p.y+.11*m));
    }
    vec3 clay=mix(vec3(.636,.43,.237),vec3(.984,.814,.526),mottling)*(.948+.11*grain);
    if(formal||village){width=min(width,spur+.267);}
    if(p.x< -6.58)width=min(width,abs(p.y-roads[0].y+.371*sin(p.x*1.319+8.68)));
    if(p.x>6.57)width=min(width,abs(p.y-roads[6].w+.433*sin(p.x*1.074-7.056)));
    float w=width+.109*sin(p.x*1.643)+.21*(m-.5)+.22*(sand-.5)+.27*(n-.5)+.08*(grain-.5);
    float edge=smoothstep(.596,.856,w);
    if(village || formal){
        vec2 cell=vec2(1.71*p.x,2.638*p.y);
        cell.x+=.5*mod(floor(cell.y),2.);
        vec2 d=abs(fract(cell)-.5);
        float tile=hash(floor(cell));
        float seams=1.-smoothstep(.433,.492,max(d.x,d.y)+.062*sand+.051*pow(d.x*d.y*4.,3.));
        vec3 paver=mix(vec3(.666,.447,.307),vec3(.99,.859,.674),tile*.565+.435*m);
        paver*=.92+.146*grain;
        clay=mix(clay*.669,paver,seams*.965);
        if(village)edge=smoothstep(6.9,7.44,length((p+vec2(.0,1.))*vec2(.78,1.25))+.18*m);
    }
    vec3 col=mix(clay,grass,edge);
    if(!village && !formal){
        float id=hash(vec2(floor(p.y*1.94),floor(p.x+.5)));
        vec2 st=vec2(1.18*spur+.16*(id-.5),.781*(fract(p.y*1.94)-.5));
        float chip=length(st)+.037*sand+.051*(m-.5)+.07*(id-.47);
        vec3 stone=mix(vec3(.604,.521,.401),vec3(.927,.822,.652),id)*(.921+.117*grain-.142*smoothstep(.24,.31,chip));
        col=mix(col,stone,edge*(1.-smoothstep(.297,.357,chip)));
    }
    if(timber)col=mix(low,high,.25*hash(floor(p*vec2(1.9,.27)))+.25*(grain+m))*shade;
    ALBEDO=col*shade*(1.-rain*.105);
    ROUGHNESS=.91-rain*.37;
    SPECULAR=.064+rain*.23;
}
