local Appearance = {}
local native_body = "units/beings/enemies/chaos_warrior_boss/chr_chaos_warrior_boss"
local armor_resource = "levels/the_last_stronghold/units/sauron_boss_armor"
local haft_resource = "levels/the_last_stronghold/units/sauron_flail_haft"
local link_resource = "levels/the_last_stronghold/units/sauron_flail_link"
local ball_resource = "levels/the_last_stronghold/units/sauron_flail_ball"
local socket_name = "j_rightweaponattach"
local cape_names = {"j_cloak_01_dynamic","j_cloak_02_dynamic","j_cloak_03_dynamic","j_cloak_04_dynamic"}
local lower_armor = {
    {"j_leftfoot",.015,.091,-.029,.151,.203,.086},
    {"j_rightfoot",.014,.090,.039,.148,.201,.086},
    {"j_leftleg",.128,-.011,.002,.299,.127,.085},
    {"j_rightleg",.128,-.010,.007,.299,.127,.086},
    {"j_leftupleg",.315,.010,-.011,.316,.131,.127},
    {"j_rightupleg",.315,.010,.011,.316,.131,.127},
}
local hem_support = {
    .6884,-.0570,.6862,-.3940,-.0972,.6862,.6929,-.1779,.6862,-.3895,-.2181,.6862,
    .6884,-.0570,.4372,-.3940,-.0972,.4372,.6929,-.1779,.4372,-.3895,-.2181,.4372,
    .6794,.0377,.4357,-.4443,-.0040,.4357,.6889,-.2194,.4357,-.4347,-.2611,.4357,
    .6794,.0377,.1096,-.4443,-.0040,.1096,.6889,-.2194,.1096,-.4347,-.2611,.1096,
    .6875,.0779,-.0406,-.4458,.0358,-.0406,.6978,-.1998,-.0406,-.4355,-.2419,-.0406,
    .6875,.0779,-.4382,-.4458,.0358,-.4382,.6978,-.1998,-.4382,-.4355,-.2419,-.4382,
    .6632,.0288,-.4356,-.4289,-.0117,-.4356,.6713,-.1911,-.4356,-.4207,-.2317,-.4356,
    .6632,.0288,-.6667,-.4289,-.0117,-.6667,.6713,-.1911,-.6667,-.4207,-.2317,-.6667
}
local joints = {
    "root_point", "j_hips", "j_spine1", "j_rightshoulder", "j_rightarm",
    "j_rightforearm", "j_righthand", "j_rightinhandindex", "j_righthandindex1",
    "j_righthandindex2", "j_righthandindex3", "j_righthandthumb1", "j_righthandthumb2",
    "j_righthandthumb3", "j_neck", "j_head", "j_leftshoulder", "j_leftarm",
    "j_leftforearm", "j_lefthand", "j_leftinhandindex", "j_lefthandindex1",
    "j_lefthandindex2", "j_lefthandindex3", "j_lefthandthumb1", "j_lefthandthumb2",
    "j_lefthandthumb3", "j_cloak_01_dynamic", "j_cloak_02_dynamic",
    "j_cloak_03_dynamic", "j_cloak_04_dynamic", "j_rightupleg", "j_rightleg",
    "j_rightfoot", "j_righttoebase", "j_leftupleg", "j_leftleg", "j_leftfoot", "j_lefttoebase",
}
local visit

-- Restore the native render model and only those equipped pieces that its inventory intends to show.
function Appearance.remove_concealment(unit)
    if not unit or not Unit.alive(unit) then return end
    Unit.set_unit_visibility(unit,true)
    local inventory = ScriptUnit.has_extension(unit,"ai_inventory_system")
    if not inventory then return end
    for i,item in ipairs(inventory.inventory_item_units) do
        if Unit.alive(item) and not inventory.dropped_items[i] and inventory.hidden_item_index ~= i then
            Unit.set_unit_visibility(item,true)
        end
    end
    for _,item in pairs(inventory.dropped_items) do
        if type(item)=="table" then
            for _,piece in pairs(item) do
                if Unit.alive(piece) then Unit.set_unit_visibility(piece,true) end
            end
        elseif Unit.alive(item) then Unit.set_unit_visibility(item,true) end
    end
end

-- Release the render-only attachments while the world that owns them is still accessible.
function Appearance.reset()
    local v = visit
    visit = nil
    local worlds = Managers.world
    if not v or not worlds or not worlds:has_world("level_world") or worlds:world("level_world") ~= v.world then return end
    for _,visual in ipairs(v.visuals) do
        if Unit.alive(visual) then World.destroy_unit(v.world,visual) end
    end
    if v.hidden then Appearance.remove_concealment(v.unit) end
end

-- Take the outfit off a body that is being replaced and leave that native body and its weapons out of sight.
function Appearance.abandon()
    if visit then visit.hidden = nil end
    Appearance.reset()
end

-- Track every visual as it is created so a failed attachment attempt can unwind immediately.
local function spawn(v,resource)
    local visual = World.spawn_unit(v.world,resource,Unit.world_position(v.unit,0),Quaternion.identity())
    if visual then v.visuals[#v.visuals+1] = visual end
    return visual
end

-- Link the authored rig to the exact champion pose and leave the native combat body intact.
local function attach(world,unit)
    if not Unit.is_a(unit,native_body) or not Unit.has_node(unit,socket_name) then return false end
    for _,resource in ipairs({armor_resource,haft_resource,link_resource,ball_resource}) do
        if not Application.can_get("unit",resource) then return false end
    end
    local v = {world=world,unit=unit,socket=Unit.node(unit,socket_name),visuals={},links={}}
    visit = v
    v.body = spawn(v,armor_resource)
    if not v.body then return false end
    for _,joint in ipairs(joints) do
        if not Unit.has_node(unit,joint) or not Unit.has_node(v.body,joint) then return false end
    end
    World.link_unit(world,v.body,0,unit,0)
    for _,joint in ipairs(joints) do
        local target = Unit.node(v.body,joint)
        if target ~= 0 then World.link_unit(world,v.body,target,unit,Unit.node(unit,joint)) end
    end
    v.haft = spawn(v,haft_resource)
    if not v.haft then return false end
    v.right = {node=Unit.node(unit,"j_righthand"),glove=Unit.node(v.body,"j_righthand")}
    v.left = {node=Unit.node(unit,"j_lefthand"),glove=Unit.node(v.body,"j_lefthand")}
    v.cape_nodes,v.body_nodes={},{}
    for i,name in ipairs(cape_names) do
        v.cape_nodes[i]={Unit.node(unit,name),Unit.node(v.body,name)}
    end
    for _,name in ipairs({"j_leftshoulder","j_rightshoulder","j_hips","j_spine1",
            "j_leftupleg","j_rightupleg","j_leftleg","j_rightleg","j_leftfoot","j_rightfoot"}) do
        v.body_nodes[name]=Unit.node(unit,name)
    end
    for _,name in ipairs({"j_head","j_leftarm","j_rightarm","j_leftforearm","j_rightforearm","j_lefthand","j_righthand"}) do
        v.body_nodes[name]=Unit.node(unit,name)
    end
    for i=1,6 do
        local link = spawn(v,link_resource)
        if not link then return false end
        v.links[i] = link
    end
    v.ball = spawn(v,ball_resource)
    if not v.ball then return false end
    Unit.set_unit_visibility(unit,false)
    v.hidden = true
    return true
end

-- Hide each locally owned item, including any copy the native death animation drops.
local function conceal_inventory(unit)
    local inventory = ScriptUnit.has_extension(unit,"ai_inventory_system")
    if not inventory then return end
    for _,item in ipairs(inventory.inventory_item_units) do
        if Unit.alive(item) then Unit.set_unit_visibility(item,false) end
    end
    for _,item in pairs(inventory.dropped_items) do
        if type(item) == "table" then
            for _,piece in pairs(item) do
                if Unit.alive(piece) then Unit.set_unit_visibility(piece,false) end
            end
        elseif Unit.alive(item) then
            Unit.set_unit_visibility(item,false)
        end
    end
end

-- Hide the native champion and all its equipment while its pre-entrance sound starts behind the doors.
function Appearance.conceal(unit)
    Unit.set_unit_visibility(unit,false)
    conceal_inventory(unit)
end

-- Position independent visual parts entirely from the replicated socket movement on each peer.
local function move(v,visual,p,r)
    Unit.set_local_position(visual,0,p)
    Unit.set_local_rotation(visual,0,r)
    World.update_unit(v.world,visual)
end

-- Solve the glove's visual wrist turn around its native wrist center with a bounded range of movement.
local function grip(wrist,rotation,offset,curl,direction)
    local wanted=Quaternion.rotate(Quaternion.inverse(rotation),direction)
    local dot=math.max(-1,math.min(1,Vector3.dot(curl,wanted)))
    local axis=Vector3.cross(curl,wanted)
    local correction=Quaternion.identity()
    if Vector3.length_squared(axis)>.00000001 then
        correction=Quaternion.axis_angle(Vector3.normalize(axis),math.min(math.acos(dot),.84))
    end
    return wrist+Quaternion.rotate(rotation,Quaternion.rotate(correction,offset)),correction
end

-- Seat the shaft between the two actual armor palms while preserving each native wrist and the swing timing.
local function held_pose(v)
    local native=Unit.world_rotation(v.unit,v.socket)
    local native_pos=Unit.world_position(v.unit,v.socket)
    local rp,lp=Unit.world_position(v.unit,v.right.node),Unit.world_position(v.unit,v.left.node)
    local rr,lr=Unit.world_rotation(v.unit,v.right.node),Unit.world_rotation(v.unit,v.left.node)
    local ro,lo=Vector3(.028417,-.014073,-.049907),Vector3(.028418,-.014075,.049908)
    local rc,lc=Vector3(.22823,.92000,.31862),Vector3(.30088,.91519,.26813)
    local right,left=rp+Quaternion.rotate(rr,ro),lp+Quaternion.rotate(lr,lo)
    local span=Vector3.length(right-left)
    local axis=Quaternion.up(native)
    local rq,lq
    if span>.12 and span<1.15 then
        axis=Vector3.normalize(right-left)
        for iteration=1,5 do
            right,rq=grip(rp,rr,ro,rc,axis)
            left,lq=grip(lp,lr,lo,lc,axis)
            axis=Vector3.normalize(right-left)
        end
    else
        right,rq=grip(rp,rr,ro,rc,axis)
        lq=Quaternion.identity()
    end
    Unit.set_local_rotation(v.body,v.right.glove,rq)
    Unit.set_local_rotation(v.body,v.left.glove,lq)
    local along=Vector3.dot(right-native_pos,axis)
    local low=span<1.15 and math.max(-.35,Vector3.length(right-left)-.64) or -.35
    local origin=right-axis*math.min(.52,math.max(low,along))
    local across=Quaternion.right(native)
    if math.abs(Vector3.dot(axis,across))>.96 then across=Quaternion.forward(native) end
    local rotation=Quaternion.look(Vector3.normalize(Vector3.cross(axis,across)),axis)
    move(v,v.haft,origin,rotation)
    return origin,rotation
end

-- Turn one normalized segment onto another, retaining the roll that the previous step supplied.
local function align_segment(a,b)
    local axis=Vector3.cross(a,b)
    if Vector3.length_squared(axis)<.00000001 then return Quaternion.identity() end
    return Quaternion.axis_angle(Vector3.normalize(axis),math.acos(math.max(-1,math.min(1,Vector3.dot(a,b)))))
end

-- Keep the cape center strip outside a capsule running along the animated body or leg.
local function outside_capsule(p,a,b,r,back)
    local ab=b-a
    local near=a+ab*math.max(0,math.min(1,Vector3.dot(p-a,ab)/math.max(.00001,Vector3.length_squared(ab))))
    local delta=p-near
    local d2=Vector3.length_squared(delta)
    if d2>=r*r then return p end
    if d2<.000001 then return near+back*r end
    return near+delta*(r/math.sqrt(d2))
end

-- Limit each link's bend and preserve its authored length after clearance projection.
local function limit_segment(p,parent,base,length,max_angle)
    local delta=p-parent
    if Vector3.length_squared(delta)<.000001 then return parent+base*length end
    local direction=Vector3.normalize(delta)
    local dot=Vector3.dot(direction,base)
    if dot<math.cos(max_angle) then
        local side=direction-base*dot
        if Vector3.length_squared(side)<.000001 then return parent+base*length end
        direction=base*math.cos(max_angle)+Vector3.normalize(side)*math.sin(max_angle)
    end
    return parent+direction*length
end

-- Advance an inertial five-point strip with a fixed step, an anchored neckline and four inextensible links.
local function cape_step(c,g,back,body,yaw,h)
    local gravity=Vector3(0,0,-9.81)
    c.p[1]:store(g[1])
    for i=2,5 do
        local vc,qc,mc
        if Script then vc,qc,mc=Script.temp_count() end
        local last=c.p[i]:unbox()
        local velocity=c.velocity[i]:unbox()
        local parent=c.p[i-1]:unbox()
        local force=gravity+(g[i]-last)*(36-i*3)
        local next_pos=last+velocity*(h*math.exp(-h*4.25))+force*(h*h)
        local bind=g[i]-g[i-1]
        local length=math.max(.01,Vector3.length(bind))
        local base=bind/length
        for pass=1,2 do
            next_pos=outside_capsule(next_pos,body.j_spine1,body.j_hips,.305,back)
            next_pos=outside_capsule(next_pos,body.j_leftupleg,body.j_leftleg,.196,back)
            next_pos=outside_capsule(next_pos,body.j_rightupleg,body.j_rightleg,.196,back)
            next_pos=outside_capsule(next_pos,body.j_leftleg,body.j_leftfoot,.145,back)
            next_pos=outside_capsule(next_pos,body.j_rightleg,body.j_rightfoot,.145,back)
            local depth=Vector3.dot(next_pos-g[i],back)
            if depth<-.028 then next_pos=next_pos+back*(-.028-depth) end
            local floor=body.floor+.07
            if next_pos.z<floor then next_pos=Vector3(next_pos.x,next_pos.y,floor) end
            next_pos=limit_segment(next_pos,parent,base,length,.38+i*.075)
        end
        local out=(next_pos-last)/h
        if Vector3.length_squared(out)>36 then out=Vector3.normalize(out)*6 end
        c.velocity[i]:store(out)
        c.p[i]:store(next_pos)
        if vc then Script.set_temp_count(vc,qc,mc) end
    end
    for i=1,4 do
        local difference=math.atan2(math.sin(yaw-c.yaw[i]),math.cos(yaw-c.yaw[i]))
        local spring=80-11*i
        c.spin[i]=c.spin[i]+(spring*difference-c.spin[i]*(11-i*.4))*h
        c.yaw[i]=c.yaw[i]+c.spin[i]*h
        local lag=math.atan2(math.sin(c.yaw[i]-yaw),math.cos(c.yaw[i]-yaw))
        local bound=.065+i*.085
        if math.abs(lag)>bound then c.yaw[i]=yaw+math.max(-bound,math.min(bound,lag)) end
    end
end

-- Sweep a common mantle frame around its pinned neckline and retain a small independent bend in each panel.
local function mantle_shape(c,g,rotations,spine_frame,heading,across,pitch,limbs)
    local up=Vector3.up()
    local direction=heading*math.sin(pitch)-up*math.cos(pitch)
    local target=Quaternion.look(Vector3.normalize(Vector3.cross(direction*-1,across)),direction*-1)
    local swing=Quaternion.multiply(target,Quaternion.inverse(spine_frame))
    local points,turns={g[1]},{}
    local upper_follow={.88,.72,.25,0}
    for i=1,4 do
        local raw=g[i+1]-g[i]
        local length=Vector3.length(raw)
        local natural=raw/length
        local expected=Quaternion.rotate(swing,natural)
        local motion=Vector3.normalize(c.p[i+1]:unbox()-c.p[i]:unbox())
        local follow=upper_follow[i]*math.max(0,math.min(1,(natural.z+.7)/.65))
        local free=Vector3.normalize(expected+(motion-expected)*(.012*i))
        local bend=Vector3.normalize(free+(natural-free)*follow)
        turns[i]=Quaternion.multiply(align_segment(expected,bend),swing)
        points[i+1]=points[i]+bend*length
    end
    local bone_rotation=Quaternion.multiply(turns[4],rotations[4])
    local local_up=Quaternion.rotate(Quaternion.inverse(bone_rotation),up)
    local normal=heading*math.cos(pitch)+up*math.sin(pitch)
    local local_normal=Quaternion.rotate(Quaternion.inverse(bone_rotation),normal)
    local bottom,front=math.huge,math.huge
    for j=1,#hem_support,3 do
        bottom=math.min(bottom,local_up.x*hem_support[j]+local_up.y*hem_support[j+1]+local_up.z*hem_support[j+2])
        front=math.min(front,local_normal.x*hem_support[j]+local_normal.y*hem_support[j+1]+local_normal.z*hem_support[j+2])
    end
    local margin=math.huge
    for _,limb in ipairs(limbs) do
        local behind=Vector3.dot(limb[1]-points[4],normal)
        for a=2,4 do behind=behind+math.abs(Vector3.dot(limb[a],normal)) end
        margin=math.min(margin,front-behind)
    end
    return points,turns,points[4].z+bottom,margin
end

-- Drive the weighted rear mantle on each peer from body movement, gravity and a damped twist that settles at rest.
local function animate_cape(v,t)
    local goals,rotations,body={},{},{}
    for i,bone in ipairs(v.cape_nodes) do
        goals[i]=Unit.world_position(v.unit,bone[1])
        rotations[i]=Unit.world_rotation(v.unit,bone[1])
    end
    for name,id in pairs(v.body_nodes) do body[name]=Unit.world_position(v.unit,id) end
    body.floor=Unit.world_position(v.unit,0).z
    local limbs={}
    for i,bounds in ipairs(lower_armor) do
        local name=bounds[1]
        local rotation=Unit.world_rotation(v.unit,v.body_nodes[name])
        limbs[i]={ body[name]+Quaternion.rotate(rotation,Vector3(bounds[2],bounds[3],bounds[4])),
            Quaternion.right(rotation)*bounds[5],Quaternion.forward(rotation)*bounds[6],Quaternion.up(rotation)*bounds[7] }
    end
    local last=goals[4]-goals[3]
    if Vector3.length_squared(last)<.000001 then return end
    goals[5]=goals[4]+Vector3.normalize(last)*.48
    local across=body.j_rightshoulder-body.j_leftshoulder
    if across.x*across.x+across.y*across.y<.000001 then return end
    local back=Vector3.normalize(Vector3(across.y,-across.x,0))
    local yaw=math.atan2(back.y,back.x)
    local c=v.cape
    local dt=c and t-c.time or 0
    if not c or dt<0 or dt>.24 or Vector3.distance_squared(c.goals[1]:unbox(),goals[1])>6.25 then
        c={goals={},p={},velocity={},yaw={yaw,yaw,yaw,yaw},spin={0,0,0,0},carry=0,time=t,heading=yaw}
        for i=1,5 do
            c.goals[i]=Vector3Box(goals[i])
            c.p[i]=Vector3Box(goals[i])
            c.velocity[i]=Vector3Box(Vector3(0,0,0))
        end
        v.cape=c
        dt=0
    end
    local h=1/90
    local available=c.carry+dt
    local elapsed=h-c.carry
    while available+1e-6>=h do
        local vc,qc,mc
        if Script then vc,qc,mc=Script.temp_count() end
        local f=math.max(0,math.min(1,elapsed/math.max(dt,.000001)))
        local g={}
        for j=1,5 do
            local old=c.goals[j]:unbox()
            g[j]=old+(goals[j]-old)*f
        end
        local turn=math.atan2(math.sin(yaw-c.heading),math.cos(yaw-c.heading))
        cape_step(c,g,back,body,c.heading+turn*f,h)
        if vc then Script.set_temp_count(vc,qc,mc) end
        available=available-h
        elapsed=elapsed+h
    end
    c.carry=math.max(0,available)
    local up=Vector3.up()
    local raw=Vector3.normalize(goals[4]-goals[1])
    local spine_frame=Quaternion.look(Vector3.normalize(Vector3.cross(raw*-1,across)),raw*-1)
    local motion=Vector3.normalize(c.p[5]:unbox()-goals[1])
    local horizontal=Vector3.normalize(Vector3.cross(up,back))
    local lag=math.atan2(math.sin(c.yaw[4]-yaw),math.cos(c.yaw[4]-yaw))
    local drift=math.max(-.38,math.min(.38,Vector3.dot(motion,horizontal)*.75+lag*.45))
    local heading=Vector3.normalize(back+horizontal*drift)
    local fabric_across=Vector3.normalize(Vector3.cross(up,heading))
    local pitch=math.max(.22,math.min(.65,.25+Vector3.dot(motion,back)*.48))
    local floor=body.floor+.015
    if c.pitch and dt>0 then pitch=math.max(pitch,c.pitch-dt*1.25) end
    local points,turns,bottom,margin=mantle_shape(c,goals,rotations,spine_frame,heading,fabric_across,pitch,limbs)
    if bottom<floor or margin<.012 then
        local lo,hi=pitch,1.17
        for pass=1,6 do
            local vc,qc,mc
            if Script then vc,qc,mc=Script.temp_count() end
            local middle=(lo+hi)*.5
            local _,_,edge,clear=mantle_shape(c,goals,rotations,spine_frame,heading,fabric_across,middle,limbs)
            if edge<floor or clear<.012 then lo=middle else hi=middle end
            if vc then Script.set_temp_count(vc,qc,mc) end
        end
        pitch=hi
        points,turns,bottom=mantle_shape(c,goals,rotations,spine_frame,heading,fabric_across,pitch,limbs)
    end
    c.pitch=pitch
    local lift=math.max(0,floor-bottom)
    for i,bone in ipairs(v.cape_nodes) do
        local inverse=Quaternion.inverse(rotations[i])
        local position=points[i]+up*(lift*(i-1)/3)
        Unit.set_local_position(v.body,bone[2],Quaternion.rotate(inverse,position-goals[i]))
        Unit.set_local_rotation(v.body,bone[2],Quaternion.multiply(inverse,Quaternion.multiply(turns[i],rotations[i])))
    end
    v.mantle = v.mantle or {}
    for i=1,5 do
        local p=points[i]+up*(lift*math.min(1,(i-1)/3))
        if i==5 then p=p+(points[5]-points[4])*.42 end
        local row=v.mantle[i]
        local width=Quaternion.rotate(turns[math.min(4,i)],Vector3.normalize(across))*(.20+i*.10)
        if row then
            row[1]:store(p)
            row[2]:store(width)
        else
            v.mantle[i]={Vector3Box(p),Vector3Box(width)}
        end
    end
    for i=1,5 do c.goals[i]:store(goals[i]) end
    c.time,c.heading=t,yaw
end

local chain_lengths={.087,.087,.087,.087,.087,.087,.265}
local chain_mass_inverse={1,1,1,1,1,1,.13}
local bend_limits={1.13,.55,.55,.55,.55,.55,.44}

-- Precompute the span and broad-phase bounds of one animated capsule.
local function capsule(a,b,r)
    local ab=b-a
    local margin=r+.36
    return {a=a,b=b,ab=ab,inv=1/math.max(.000001,Vector3.length_squared(ab)),r=r,
        x0=math.min(a.x,b.x)-margin,x1=math.max(a.x,b.x)+margin,
        y0=math.min(a.y,b.y)-margin,y1=math.max(a.y,b.y)+margin,
        z0=math.min(a.z,b.z)-margin,z1=math.max(a.z,b.z)+margin}
end

-- Build broad-phase boxes and capsule axes for the moving armor, including the helmet crest and gloves.
local function chain_obstacles(v,handle,axis)
    local bones={}
    for name,id in pairs(v.body_nodes) do bones[name]=Unit.world_position(v.unit,id) end
    local obstacles={}
    local function add(a,b,r)
        obstacles[#obstacles+1]=capsule(a,b,r)
    end
    add(bones.j_hips,(bones.j_leftshoulder+bones.j_rightshoulder)*.5,.335)
    add(bones.j_leftshoulder,bones.j_rightshoulder,.32)
    local neck=bones.j_head
    local head=Unit.world_rotation(v.unit,v.body_nodes.j_head)
    add(neck,neck+Quaternion.rotate(head,Vector3(.545,-.05,0)),.235)
    for _,side in ipairs({"j_left","j_right"}) do
        add(bones[side.."arm"],bones[side.."forearm"],.18)
        add(bones[side.."forearm"],bones[side.."hand"],.175)
        add(bones[side.."hand"],bones[side.."hand"],.17)
        add(bones[side.."upleg"],bones[side.."leg"],.23)
        add(bones[side.."leg"],bones[side.."foot"],.18)
    end
    add(handle-axis*.73,handle+axis*.65,.071)
    if v.mantle then
        for i=1,5 do
            local p=v.mantle[i][1]:unbox()
            local edge=v.mantle[i][2]:unbox()
            add(p-edge,p+edge,.14)
            if i>1 then
                local mid=(p+v.mantle[i-1][1]:unbox())*.5
                local middle_edge=(edge+v.mantle[i-1][2]:unbox())*.5
                add(mid-middle_edge,mid+middle_edge,.14)
            end
        end
    end
    return obstacles
end

-- Preserve collider endpoints between render updates so every fixed step sees the interpolated body and cloak.
local function remember_obstacles(c,obstacles)
    c.obstacles=c.obstacles or {}
    for i,o in ipairs(obstacles) do
        local row=c.obstacles[i]
        if row then row[1]:store(o.a);row[2]:store(o.b)
        else c.obstacles[i]={Vector3Box(o.a),Vector3Box(o.b)} end
    end
end

-- Reconstruct the moving collision capsules at one substep's own timestamp.
local function sample_obstacles(c,obstacles,f)
    if f>.9999 or not c.obstacles or #c.obstacles~=#obstacles then return obstacles end
    local fixed={}
    for i,o in ipairs(obstacles) do
        local a,b=c.obstacles[i][1]:unbox(),c.obstacles[i][2]:unbox()
        fixed[i]=capsule(a+(o.a-a)*f,b+(o.b-b)*f,o.r)
    end
    return fixed
end

-- Resolve the weight and individual connectors against the ground and the current body capsules.
local function chain_contact(p,r,ground,obstacles,radial)
    for _,o in ipairs(obstacles) do
        if p.x>o.x0 and p.x<o.x1 and p.y>o.y0 and p.y<o.y1 and p.z>o.z0 and p.z<o.z1 then
            local k=math.max(0,math.min(1,Vector3.dot(p-o.a,o.ab)*o.inv))
            local center=o.a+o.ab*k
            local d=p-center
            local d2=Vector3.length_squared(d)
            local limit=o.r+r
            if d2<limit*limit then
                p=center+(d2>.000001 and d*(limit/math.sqrt(d2)) or radial*limit)
            end
        end
    end
    if p.z<ground+r then p=Vector3(p.x,p.y,ground+r) end
    return p
end

-- Enforce the articulated distances with a pinned first endpoint and a heavier terminal mass.
local function chain_distances(c,pin)
    for i=7,1,-1 do
        local previous=i>1 and c.pos[i-1]:unbox() or pin
        local next_pos=c.pos[i]:unbox()
        local delta=next_pos-previous
        local d=Vector3.length(delta)
        if d>.00001 then
            local w0=i>1 and chain_mass_inverse[i-1] or 0
            local w1=chain_mass_inverse[i]
            local correction=delta*((d-chain_lengths[i])/(d*(w0+w1)))
            if i>1 then c.pos[i-1]:store(previous+correction*w0) end
            c.pos[i]:store(next_pos-correction*w1)
        end
    end
end

-- Apply hinge limits and project obstacles while preserving each eye-to-eye length from the pin outwards.
local function chain_shape(c,pin,axis,radial,ground,obstacles)
    local p,dir=pin,axis
    for i=1,7 do
        local length=chain_lengths[i]
        local point=c.pos[i]:unbox()
        local radius=i==7 and .343 or .051
        point=limit_segment(point,p,dir,length,bend_limits[i])
        point=chain_contact(point,radius,ground,obstacles,radial)
        point=limit_segment(point,p,dir,length,bend_limits[i])
        local next_dir=(point-p)/length
        local left=(7-i)*.087+.265
        local slope=(ground+.345-p.z)/(i==7 and length or left)
        if next_dir.z<slope then
            local z=math.min(.99,slope)
            local xy=Vector3(next_dir.x,next_dir.y,0)
            if Vector3.length_squared(xy)<.000001 then xy=radial end
            next_dir=Vector3.normalize(xy)*math.sqrt(1-z*z)+Vector3.up()*z
            point=p+next_dir*length
        end
        c.pos[i]:store(point)
        p,dir=point,next_dir
    end
end

-- Advance one fixed-duration position-based dynamics step, with gravity, inertial velocity and constraint impulses.
local function chain_step(c,pin,axis,radial,ground,obstacles,h)
    for i=1,7 do
        local p=c.pos[i]:unbox()
        c.old[i]:store(p)
        local velocity=c.velocity[i]:unbox()*math.exp(-h*(i==7 and 2.8 or 3.7))
        c.pos[i]:store(p+velocity*h+Vector3(0,0,-9.81*h*h))
    end
    for pass=1,8 do
        local vc,qc,mc
        if Script then vc,qc,mc=Script.temp_count() end
        chain_distances(c,pin)
        if pass==3 or pass==8 then
            chain_shape(c,pin,axis,radial,ground,obstacles)
        else
            for i=1,7 do
                c.pos[i]:store(chain_contact(c.pos[i]:unbox(),i==7 and .351 or .051,ground,obstacles,radial))
            end
        end
        if vc then Script.set_temp_count(vc,qc,mc) end
    end
    for i=1,7 do
        local velocity=(c.pos[i]:unbox()-c.old[i]:unbox())/h
        local speed=Vector3.length(velocity)
        if speed>16 then velocity=velocity*(16/speed) end
        c.velocity[i]:store(velocity)
    end
end

-- Seed the seven free particles from the grip, keeping their world-space momenta isolated per encounter.
local function new_chain(pin,axis,radial,ground,obstacles,t)
    local c={pos={},old={},velocity={},carry=0,time=t,pin=Vector3Box(pin),axis=Vector3Box(axis)}
    local p=pin
    local down=Vector3.normalize(radial*.6-Vector3.up())
    for i=1,7 do
        p=p+down*chain_lengths[i]
        c.pos[i]=Vector3Box(p)
        c.old[i]=Vector3Box(p)
        c.velocity[i]=Vector3Box(Vector3(0,0,0))
    end
    chain_shape(c,pin,axis,radial,ground,obstacles)
    remember_obstacles(c,obstacles)
    return c
end

-- Let the first forged ring bear against the actual oval eye as its angle changes around the pin.
local function swivel(eye,shaft,direction)
    local local_dir=Quaternion.rotate(Quaternion.inverse(shaft),direction)
    local x,z=.043*local_dir.x,.068*local_dir.z
    local norm=math.sqrt(x*x+z*z)
    if norm<.000001 then return eye+Quaternion.up(shaft)*.054 end
    return eye+Quaternion.rotate(shaft,Vector3(.043*x/norm,0,.068*z/norm))-direction*.011
end

-- Parallel-transport alternating forged eye planes down the hinged chain, including the ball's terminal eye.
local function draw_chain(v,c,pin,shaft)
    local p=pin
    local previous_normal=Quaternion.forward(shaft)
    for i=1,7 do
        local q=c.pos[i]:unbox()
        local delta=q-p
        local dir=Vector3.normalize(delta)
        local normal=Vector3.cross(dir,previous_normal)
        if Vector3.length_squared(normal)<.00001 then normal=Vector3.cross(dir,Quaternion.right(shaft)) end
        local r=Quaternion.look(dir,Vector3.normalize(normal))
        move(v,i==7 and v.ball or v.links[i],i==7 and q or p+delta*.5,r)
        p,previous_normal=q,Quaternion.up(r)
    end
end

-- Pin the first connector to the animated haft and integrate the jointed weight in world space.
local function animate(v,t)
    local handle,r=held_pose(v)
    local axis=Quaternion.up(r)
    local root=Unit.world_position(v.unit,0)
    local eye=handle+axis*.711
    local c=v.chain
    local pin=c and swivel(eye,r,c.leading:unbox()) or eye+axis*.054
    local horizontal=Vector3(pin.x-root.x,pin.y-root.y,0)
    local radial=Vector3.length_squared(horizontal)>.00001 and Vector3.normalize(horizontal) or Vector3.right()
    local ground=root.z
    if c and PhysicsWorld and World.physics_world then
        local endpoint=c.pos[7]:unbox()
        if endpoint.z<root.z+1.2 then
            local from=Vector3(endpoint.x,endpoint.y,root.z+.9)
            local hit,at,_,normal=PhysicsWorld.immediate_raycast(World.physics_world(v.world),from,
                Vector3(0,0,-1),2.75,"closest","types","statics","collision_filter","filter_ai_mover")
            if hit and normal.z>.55 then ground=at.z end
        end
    end
    local obstacles=chain_obstacles(v,handle,axis)
    local dt=c and t-c.time or 0
    if not c or dt<0 or dt>.24 or Vector3.distance_squared(pin,c.pin:unbox())>6.25 then
        pin=eye+axis*.054
        c=new_chain(pin,axis,radial,ground,obstacles,t)
        v.chain=c
    else
        local previous=c.pin:unbox()
        local from_axis=c.axis:unbox()
        local h=1/120
        local available=c.carry+dt
        local elapsed=h-c.carry
        while available+1e-6>=h do
            local vc,qc,mc
            if Script then vc,qc,mc=Script.temp_count() end
            local f=math.max(0,math.min(1,elapsed/math.max(dt,.000001)))
            local fixed_pin=previous+(pin-previous)*f
            local fixed_axis=from_axis+(axis-from_axis)*f
            if Vector3.length_squared(fixed_axis)<.000001 then fixed_axis=axis end
            chain_step(c,fixed_pin,Vector3.normalize(fixed_axis),radial,ground,sample_obstacles(c,obstacles,f),h)
            available=available-h
            elapsed=elapsed+h
            if vc then Script.set_temp_count(vc,qc,mc) end
        end
        c.carry=math.max(0,available)
        c.axis:store(axis)
        c.time=t
        if available>.000001 then chain_shape(c,pin,axis,radial,ground,obstacles) end
    end
    local lead=Vector3.normalize(c.pos[1]:unbox()-pin)
    local bearing=swivel(eye,r,lead)
    local shift=bearing-pin
    for i=1,7 do c.pos[i]:store(c.pos[i]:unbox()+shift) end
    if c.leading then c.leading:store(lead) else c.leading=Vector3Box(lead) end
    c.pin:store(bearing)
    remember_obstacles(c,obstacles)
    draw_chain(v,c,bearing,r)
end

-- Reconcile one explicitly identified encounter boss and keep its armor on through the death animation.
function Appearance.update(world,unit,t)
    if visit and (visit.world ~= world or visit.unit ~= unit or not Unit.alive(visit.unit)) then Appearance.reset() end
    if not world or not unit or not Unit.alive(unit) then return false end
    if not visit and not attach(world,unit) then
        Appearance.reset()
        return false
    end
    conceal_inventory(unit)
    animate_cape(visit,t)
    animate(visit,t)
    World.update_unit(world,visit.body)
    return true
end

return Appearance
