shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float dusk;
uniform float rain;
uniform int surface;
uniform float seam=0.;
uniform vec3 grip=vec3(0.);
uniform bool seat=false;
uniform bool has_skirt=false;
uniform vec4 knees=vec4(0.);
uniform float face_scale=0.;
uniform vec2 affect=vec2(0.);
uniform vec4 joint=vec4(0.,0.,0.,1.);
varying vec3 pigment;
varying vec3 local;
void vertex() {
    pigment=pow(max(COLOR.rgb,vec3(.00016)),vec3(.45455));
    local=VERTEX;
    if(has_skirt && local.y<.088) {
        float side=smoothstep(-.157,.157,local.x);
        float hem=smoothstep(.0,.335,.088-local.y);
        float span=mix(knees.x,knees.y,side);
        float move=clamp(span,-.32,.32);
        VERTEX.z+=hem*(.74*move+local.z*abs(move)*.65);
        VERTEX.x+=hem*mix(knees.z,knees.w,side)*.682;
        VERTEX.y+=hem*.394*move*move;
        NORMAL.y+=hem*move*1.1*NORMAL.z;
    }
    if(seat) {
        // Fade the lower edge of the seat into the two trouser panels.
        float gather=smoothstep(.03,.13,-local.y);
        VERTEX.y+=.047*gather;
        VERTEX.z*=1.-.33*gather;
        VERTEX.x*=1.-.25*gather;
        NORMAL=normalize(mix(NORMAL,vec3(0.,-.18,sign(local.z)),.42*gather));
    }
    if(abs(grip.x)>.01){
        // Two knuckles per finger. The thumb and palm stay attached.
        float depth=-local.y;
        float little=1.-smoothstep(-.046,.048,local.z);
        float index=smoothstep(.034,.051,local.z);
        float amount=grip.y*mix(.81,1.05,little)*(1.-index*grip.z);
        float part=1.04*amount*smoothstep(.028,.057,depth);
        float tip=.93*amount*smoothstep(.057,.088,depth+.019*little);
        vec2 pivot=vec2(.007*grip.x,-.036);
        vec2 distal=vec2(.002*grip.x,-.077+.017*little);
        float a=-grip.x*part;
        float b=-grip.x*tip;
        mat2 r1=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
        mat2 r2=mat2(vec2(cos(b),sin(b)),vec2(-sin(b),cos(b)));
        VERTEX.xy=pivot+r1*(distal-pivot+r2*(local.xy-distal));
        NORMAL.xy=r1*r2*NORMAL.xy;
        VERTEX.z-=.105*local.z*grip.y*smoothstep(.036,.103,depth);
    }
    if(face_scale>.01) {
        vec3 p=local/face_scale;
        float jaw=smoothstep(.548,.98,-p.y)*smoothstep(-.075,.729,p.z);
        vec2 d=(vec2(abs(p.x),p.y)-vec2(.445,-.311))*vec2(4.6,6.4);
        float cheek=exp(-dot(d,d))*smoothstep(.415,.656,p.z);
        VERTEX.y+=face_scale*(.047*cheek*affect.x-.058*jaw*affect.y);
        VERTEX.z+=face_scale*(.021*cheek*affect.x-.017*jaw*affect.y);
        pigment.gb*=vec2(1.)-.079*max(0.,affect.x)*cheek;
    }
    // Keep an unbroken fabric surface through the joint. Interpolate the
    // rotation, not positions, to preserve volume at a bent elbow or knee.
    if(seam>0.){
        float w=smoothstep(seam-.104,seam+.104,-local.y);
        vec4 q=normalize(mix(vec4(0.,0.,0.,1.),joint,w));
        vec3 p=local+vec3(0.,seam,0.);
        VERTEX+=2.*cross(q.xyz,cross(q.xyz,p)+q.w*p);
        NORMAL=normalize(NORMAL+2.*cross(q.xyz,cross(q.xyz,NORMAL)+q.w*NORMAL));
    }
}
float speckle(vec2 p) {
    vec3 n=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z)-.5;
}
void fragment(){
    vec3 n=normalize(NORMAL);
    vec3 v=normalize(VIEW);
    float facing=clamp(dot(n,v),.0,1.);
    vec3 key=normalize(vec3(-.72,.658,.724));
    vec3 half_dir=normalize(v+key);
    float diffuse=dot(n,key);
    float rim=pow(1.-facing,3.8);
    float edge=max(0.,dot(n,normalize(vec3(.937,.694,-.465))));
    float blue=max(0.,dot(n,normalize(vec3(-.79,.663,-.717))));
    vec3 base=pigment;
    float shade=smoothstep(-.838,.996,diffuse);
    vec3 warm=vec3(1.,.839,.645);
    vec3 glow=vec3(1.,.757,.508)*edge*edge+blue*blue*vec3(.664,.836,1.);
    vec3 fill=mix(vec3(.508,.416,.538),vec3(1.126,1.119,1.094),shade);
    vec3 c=fill*base;
    float hot=max(0.,dot(n,half_dir));
    float underside=clamp(-n.y,0.,1.);
    float pixel=length(fwidth(local));
    float fine=1.-smoothstep(.0008,.003,pixel);
    float grain=speckle(floor((local.xy+local.z*vec2(.33,-.286))*1861.));
    if(surface==1){
        // Warm light leaking into the penumbra, peach bounce below the jaw.
        vec3 shadow=vec3(.678,.417,.499);
        c=base*mix(shadow,vec3(1.092,1.113,1.163),shade);
        c+=base*vec3(.071,.044,.023)*max(.0,n.y+.066);
        c+=vec3(.136,.194,.229)*base*(pow(hot,31.)*.62+.39*pow(hot,7.));
        c+=base*vec3(.153,.026,.008)*(1.-abs(diffuse))*(1.-shade);
        c+=vec3(.056,.026,.019)*pow(hot,95.);
        c*=.886+.114*smoothstep(-.19,-.093,local.y);
        c*=1.+grain*.026*fine;
        c+=glow*base*.346;
    }else if(surface==2){
        c=base*(.842+.217*shade)+vec3(.137,.151,.166)*pow(hot,52.);
        if(face_scale>.01)c=base*(.751+.313*shade)+vec3(.118,.06,.053)*pow(hot,32.);
        c+=vec3(.047,.065,.089)*pow(max(0.,dot(n,normalize(vec3(.04,.44,1.)))),27.);
        rim*=.216;
        glow*=.19;
    }else if(surface==3){
        vec2 axis=vec2(UV.x,1.-UV.y);
        float fibre=smoothstep(.86,.95,length(axis));
        float a=atan(axis.y,axis.x+.00001);
        float density=1.-smoothstep(.075,.373,length(fwidth(axis)));
        float grooves=sin(21.*a+1.79*sin(a*5.))*.53+.295*cos(35.*a)+.175*sin(a*67.);
        float silky=clamp(1.-abs(dot(n,half_dir)-.901)*3.376,0.,1.);
        c=base*mix(vec3(.532,.376,.439),vec3(1.185,1.146,1.084),shade);
        c+=base*warm*pow(hot,11.)*.23+vec3(.071,.068,.084)*pow(hot,28.);
        c+=fibre*(vec3(.072,.064,.071)+base*.14)*silky*silky*(.53+.47*density*grooves);
        c*=1.+.179*grooves*fibre*density;
        float straw=sin(1386.*local.y-187.*local.x)*cos(1294.*local.z+533.*local.x);
        c*=1.+mix(.084*straw+.059*grain,.033*grain,fibre)*fine;
        c+=glow*(base*.192+.146);
    }else{
        // Fine diagonal twill, with a second thread to keep broad highlights soft.
        vec2 plane=vec2(local.x+.83*local.z,local.y-.517*local.z);
        vec2 phase=plane*vec2(944.,871.);
        float weave=sin(phase.x+phase.y)*sin(phase.x-phase.y);
        c*=1.+fine*(weave*.066+grain*.097);
        c+=pow(hot,9.)*vec3(.047,.047,.061);
        c+=glow*.102;
    }
    c+=warm*rim*.104+glow*(.186+.29*rim);
    c+=vec3(.169,.071,.043)*underside*base;
    c=mix(c,c*vec3(1.126,.872,.734),.664*(1.-abs(2.*dusk-1.)));
    c=mix(c,c*vec3(.448,.561,.806)+base*vec3(.233,.133,.067)*underside,dusk*dusk);
    ALBEDO=c*(1.-.104*rain);
}
