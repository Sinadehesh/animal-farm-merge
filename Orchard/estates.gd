extends RefCounted
## Model coordinates are in the same frame as the original game parts.
## A cached location owns its material. Replay works through the existing
## select() registry, so there is no separate map completion flag.
const PLANS={
    "henhouse":[["bantam","barn36",-3.36,-4.47,.152,.807]],
    "bigbarn":[["panelling","",0,0,0,1.],["chandeliers","barn65",0,0,0,1.]],
    "fieldgate":[["harvest","farm6",-2.98,-2.484,0,1.]],
    "berryrows":[["preserves","farm61",1.754,-3.147,0,1.]],
    "orchard":[["cider","farm77",5.478,-5.652,-.196,.722]],
    "meadow":[["croft","hay43",.42,-6.84,-.12,1.]],
    "stables":[["bridle","hay5",-3.946,-4.518,.117,.923]],
    "windmill":[["miller","hay69",-2.85,-4.34,0,1.]],
    "leafpiles":[["maple","fert46",2.131,-3.96,-.08,1.]],
    "compostbins":[["raincatcher","fert16",2.184,-3.764,0,1.]],
    "mushrooms":[["morel","fert28",-2.742,-3.967,0,1.],["knocker","fert80",-2.742,-2.586,0,1.]],
    "muddyshore":[["osprey","aqua30",-2.,-8.293,0,.884]],
    "lilypond":[["lotus","aqua15",-2.,-8.728,0,.935]],
    "boatdock":[["marina","aqua76",3.924,-5.25,-.166,1.]],
    "gardengate":[["lemon","flower45",-2.98,-2.752,0,1.]],
    "rosearch":[["garland","flower20",-2.98,-2.745,0,1.]],
    "greenhouse":[["wintergarden","flower24",-1.527,-4.463,0,1.]],
    "town":[["belfry","town6",-.14,-3.039,0,1.]],
    "market":[["loggia","flower1",-1.314,-5.449,0,1.]]
}
const PALETTE={
    "henhouse":["4d792c","a6bc49"],"fieldgate":["49672a","b2b953"],
    "berryrows":["38642d","9abc55"],"orchard":["47642f","abb64a"],
    "meadow":["496832","a6ba51"],"stables":["58652e","b6b257"],
    "windmill":["5e7134","c2bc59"],"leafpiles":["6e4625","cd963b"],
    "compostbins":["485c2c","899946"],"mushrooms":["304b39","83a94c"],
    "muddyshore":["4e663e","aabc6a"],"lilypond":["385633","96b358"],
    "boatdock":["3f6551","8baa5b"],"gardengate":["45682f","9aba55"],
    "rosearch":["365b33","97b451"],"greenhouse":["436747","a2bd5e"],
    "town":["5e6a39","bbba6b"],"market":["4d6e41","a5ba5d"],
    "bigbarn":["42251e","936140"]
}
func install(k):
    var z=k.zone
    var colors=PALETTE[z]
    k.skin.set_shader_parameter("high",Color(colors[1]))
    k.skin.set_shader_parameter("low",Color(colors[0]))
    k.skin.set_shader_parameter("village",z in ["market","town"])
    k.skin.set_shader_parameter("formal",z in ["gardengate","rosearch","greenhouse"])
    k.skin.set_shader_parameter("timber",k.indoor)
    k.skin.set_shader_parameter("furrows",z in ["fieldgate","berryrows","meadow"])
    var enamel=ShaderMaterial.new()
    enamel.shader=preload("res://enamel.gdshader")
    k.finishes["enamel"]=enamel
    for part in PLANS[z]:
        var anchor=k.world if part[1]=="" else k.select(k.world,part[1])
        var obj=load("res://atelier/%s.glb"%part[0]).instantiate()
        obj.name="Vale_"+part[0]
        obj.position=Vector3(part[2],0,part[3])
        obj.rotation.y=part[4]
        obj.scale=Vector3.ONE*part[5]
        anchor.add_child(obj)
        for mesh in obj.find_children("*","MeshInstance3D",true,false):
            mesh.material_override=enamel
        if not k.indoor and part[0] not in ["morel","knocker","lotus","osprey","marina"]:
            k.shadow(anchor,part[2],part[3],2.96*part[5],1.649*part[5])
