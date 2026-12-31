shader_type spatial;
render_mode diffuse_lambert, cull_disabled;
varying vec3 pt;
varying vec3 finish;
void vertex(){
    pt=VERTEX;
    finish=pow(max(COLOR.rgb,vec3(.001)),vec3(.449));
}
float seed_mark(vec2 p,float r,float w){
    return 1.-smoothstep(r-w,r+w,length(p));
}
float stroke(vec2 p,vec2 a,vec2 b,float radius,float w){
    vec2 v=b-a;
    vec2 q=p-a;
    return seed_mark(q-v*clamp(dot(q,v)/dot(v,v),0.,1.),radius,w);
}
// Whitewash stencil on the standing seams. The grain and emblem stay
// registered to each roof panel when the camera orbits the barn.
float wheat(vec2 p,float w){
    p.x=abs(p.x);
    float ring=1.-smoothstep(.017-w,.017+w,abs(length(p)-.839));
    float stamp=ring*(1.-smoothstep(.45,.707,p.y));
    for(int i=0;i<6;i++){
        float a=float(i)*.45-.87;
        vec2 leaf=p-vec2(cos(a),sin(a))*.716;
        stamp=max(stamp,seed_mark(vec2(dot(leaf,vec2(cos(a-.61),sin(a-.61))),dot(leaf,vec2(-sin(a-.61),cos(a-.61)))*2.57),.142,w));
    }
    stamp=max(stamp,seed_mark(p-vec2(.0,.814),.056,w));
    // Wings, forked tail and breast of a swallow.
    float wing=.121+.422*p.x;
    float tip=1.-smoothstep(.505,.596,p.x);
    stamp=max(stamp,tip*(1.-smoothstep(.136-w,.136+w,abs(p.y-wing+.04*sin(p.x*7.))+.18*p.x)));
    stamp=max(stamp,stroke(p,vec2(.023,-.01),vec2(.362,-.061),.031,w));
    stamp=max(stamp,stroke(p,vec2(.346,-.057),vec2(.518,.292),.034,w));
    stamp=max(stamp,seed_mark(p*vec2(1.7,.98),.238,w));
    stamp=max(stamp,stroke(p,vec2(.041,-.165),vec2(.225,-.477),.046,w));
    return stamp;
}
void fragment(){
    float h=pt.x*19.+pt.z*17.+.35*sin(4.4*pt.y+pt.x);
    float grain=sin(7.*h+1.6*sin(h*2.7)+sin(h*5.2))*.018+.021*sin(h*2.);
    vec3 base=finish;
    float rough=.77;
    vec2 q=vec2(pt.z+1.213,(pt.y-3.634)*1.162);
    float w=clamp(fwidth(q.x)+fwidth(q.y),.012,.077)*.45;
    if(pt.x< -1.834 && abs(q.x)<1. && abs(q.y)<1.){
        float mark=wheat(q,w);
        base=mix(base,vec3(.931,.924,.819),.79*mark);
    }
    if(pt.y>2.65 && pt.y<5.34 && pt.z<2.235){
        rough=.61;
        base*=1.+.041*cos(3.2*pt.z+1.74*sin(pt.x*3.13))+.014*sin(22.7*pt.z+.5*pt.y);
    }
    ALBEDO=base*(1.+grain);
    ROUGHNESS=rough;
    SPECULAR=.14;
}
