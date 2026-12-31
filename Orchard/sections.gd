extends RefCounted
## The actual campaign tracks every repair separately. The non-saving
## guided tour plays back groups in a curated order.
var ids=[]
var groups=[]
var moments=[]

func _init(locations,plan):
    ids=locations.keys()
    var covered={}
    for beat in plan.beats:
        moments.append(beat[0])
        var new_ids=[]
        for id in beat[1]:
            if not covered.has(id):
                new_ids.append(id)
                covered[id]=true
        groups.append(new_ids)
    for id in ids:
        if not covered.has(id):groups[-1].append(id)

func flags(garden):
    var bits=PackedByteArray()
    for id in ids:bits.append(255 if garden.done(id) else 0)
    return bits

