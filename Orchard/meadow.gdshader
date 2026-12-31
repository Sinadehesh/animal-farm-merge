shader_type spatial;
render_mode diffuse_lambert, specular_disabled, cull_disabled;
uniform vec4 roads[16];
uniform int links;
uniform bool crossing;
varying vec3 site;
float hash(vec2 p){
    vec3 n=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}
float noise2(vec2 p){
    vec2 i=floor(p),u=fract(p);
    u=u*u*(3.0-2.0*u);
    return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
void vertex(){site=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=site.xz;
    float blob=noise2(p*.82), brush=noise2(p*vec2(4.,8.)), fleck=noise2(p*19.);
    // The farm lane and the garden paths meet at the front landing.
    float lane=33.;
    float spur=33.;
    for(int i=0;i<links;i++){
        vec2 v=roads[i].zw-roads[i].xy;
        vec2 t=p-roads[i].xy;
        float d=length(t-v*clamp(dot(t,v)/max(dot(v,v),.001),0.,1.));
        if(i<7){lane=min(lane,d);}else{spur=min(spur,d);}
    }
    float grain=noise2(p*39.);
    // The farm lane trails away past the west boundary.
    if(p.x< -6.5){lane=min(lane,abs(p.y-1.82-.74*sin(.745*(p.x+6.5))));}
    if(p.x>6.56){lane=min(lane,abs(p.y-1.25+.51*sin(.91*(p.x-6.56))));}
    float edge=.14*(brush-.5)+.28*(blob-.55)+.185*(fleck-.5)+.129*(grain-.5);
    float turf_val=.31*blob+.26*noise2(p*.39)+.24*brush+.12*fleck+.07*grain;
    vec3 field=mix(vec3(.216,.389,.122),vec3(.641,.764,.257),turf_val);
    vec2 barn=mat2(vec2(.9895,.1445),vec2(-.1445,.9895))*(p+vec2(3.01,4.06));
    float foot=max(abs(barn.x)-2.57,barn.y-1.973);
    float shade=1.-.44*smoothstep(5.5,12.,length(p*vec2(.884,.967)))-.124*smoothstep(2.2,6.4,p.y);
    shade*=.47+.53*smoothstep(.0,1.173,foot);
    // Soft shadows stay readable with real-time shadow maps disabled.
    float overhang=max(abs(barn.x+3.09)-.647,abs(barn.y+1.31)-2.651);
    shade*=.49+.51*smoothstep(-.4,.673,overhang);
    vec2 tree=(p-vec2(7.7,-3.54))*vec2(1.,.916);
    shade*=.58+.42*smoothstep(.04,2.886,length(tree)+.5*brush-.21);
    shade*=.69+.31*smoothstep(.5,2.64,length(p-vec2(1.19,-7.41))+.4*brush);
    shade*=.86+.14*smoothstep(.0,1.11,abs(p.x-4.2)-1.23);
    shade*=.97+.052*noise2(p*1.51);
    float lightwell=1.-smoothstep(.76,3.4,length(p-vec2(-1.,1.4)));
    field+=vec3(.034,.051,.0)*lightwell;
    vec3 soil=mix(vec3(.683,.501,.263),vec3(.951,.791,.504),.23+.46*blob+.13*brush+.14*grain+.07*fleck);
    soil+=.069*(grain-.5);
    float road=lane+.68*edge+.181*sin(.926*p.x+1.6)+.041*sin(p.x*3.1);
    field=mix(soil,field,smoothstep(.537,.719,road));
    float land=length((barn-vec2(0.,2.15))*vec2(.62,.95));
    field=mix(mix(soil*.672,vec3(.538,.424,.265),.31),field,smoothstep(1.012,1.165,land+edge));
    float step_count=floor((p.y+.10)*1.99);
    float alt=hash(vec2(step_count,floor(p.x+.5)))-.5;
    vec2 stone=vec2(spur+.108*alt,fract((p.y+.10)*1.99)-.5);
    float slab=length(stone*vec2(1.09,.726))+.059*(brush-.46)+.024*(fleck-.5)+edge*.052+.091*alt;
    float rim=smoothstep(.297,.352,slab);
    vec3 pebble=mix(vec3(.601,.549,.421),vec3(.836,.777,.646),.6+alt);
    pebble*=.938+.103*grain-.093*stone.y-.151*smoothstep(.246,.309,slab);
    float paving=smoothstep(.56,.78,road)*(1.-smoothstep(.2,.48,spur));
    field=mix(field,mix(pebble,field*(.729+.271*smoothstep(.36,.43,slab)),rim),paving);
    shade*=.881+.089*noise2(p*.441);
    ALBEDO=field*shade;
    ROUGHNESS=1.;
}
