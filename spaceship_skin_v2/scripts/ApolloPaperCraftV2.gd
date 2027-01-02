extends RefCounted
## Apollo Paper-Craft V2. Continuous station loft + attached swept wings.
## Coordinate mapping intentionally matches scripts/camera/hd2d_starclan.gd.
const U := 32.0
const CX := 1240.0
const CY := 552.0
const OX := 0.35
const SX := 155.0
const SZ := 139.0
const YK := 3.05
const Y_LIFT := 0.05
const TEX := "res://spaceship_skin_v2/assets/textures/"
# Width envelope is derived from the three interior 'inside' rectangles.
# Longitudinal x stations ease between the narrow engine/cockpit and wide midship.
const STATIONS := [
    [-6.60,0.82],[-6.25,1.38],[-5.90,1.38],[-3.72,1.38],
    [-3.48,1.70],[-3.18,2.20],[-2.78,2.748],[2.78,2.748],
    [3.18,2.20],[3.48,1.70],[3.72,1.38],[6.45,1.38],
    [6.85,1.38],[7.02,1.20],[7.22,0.72]
]
const Y_BOTTOM := 0.18
const Y_TOP := 2.22
const BEVEL_Y := 0.28
const BEVEL_Z := 0.24
const WING_ROOT_X0 := -3.05
const WING_ROOT_X1 := 0.75
const WING_TIP_X0 := -2.20
const WING_TIP_X1 := 1.25
const WING_SPAN := 2.35
const WING_THICK := 0.13

static func _world(p: Vector3) -> Vector3:
    return Vector3((CX+(p.x-OX)*SX)/U,p.y*YK+Y_LIFT,(CY+p.z*SZ)/U)

static func _tex(name:String)->Texture2D:
    var path:=TEX+name+".png"
    return load(path) as Texture2D if ResourceLoader.exists(path) else null

static func _mat(name:String)->StandardMaterial3D:
    var m:=StandardMaterial3D.new()
    m.albedo_texture=_tex(name)
    m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
    m.cull_mode=BaseMaterial3D.CULL_DISABLED
    m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
    m.roughness=0.88
    return m

static func _add_face(st:SurfaceTool,pts:Array[Vector3],uvs:Array[Vector2],reverse:=false)->void:
    for i in range(1,pts.size()-1):
        var order:Array=[0,i+1,i] if reverse else [0,i,i+1]
        for idx in order:
            st.set_uv(uvs[idx])
            st.add_vertex(_world(pts[idx]))

static func _commit(parent:Node3D,node_name:String,st:SurfaceTool,mat:Material)->void:
    st.generate_normals()
    var mi:=MeshInstance3D.new()
    mi.name=node_name
    mi.mesh=st.commit()
    mi.material_override=mat
    parent.add_child(mi)

static func _half_width(x:float)->float:
    if x<=float(STATIONS[0][0]): return float(STATIONS[0][1])
    for i in range(STATIONS.size()-1):
        var a:Array=STATIONS[i]; var b:Array=STATIONS[i+1]
        if x<=float(b[0]):
            var t:float=(x-float(a[0]))/maxf(0.0001,float(b[0])-float(a[0]))
            t=t*t*(3.0-2.0*t)
            return lerpf(float(a[1]),float(b[1]),t)
    return float(STATIONS.back()[1])

static func _ring(x:float,half:float)->Array[Vector3]:
    return [
        Vector3(x,Y_TOP,-half+BEVEL_Z),Vector3(x,Y_TOP,half-BEVEL_Z),
        Vector3(x,Y_TOP-BEVEL_Y,half),Vector3(x,Y_BOTTOM+BEVEL_Y,half),
        Vector3(x,Y_BOTTOM,half-BEVEL_Z),Vector3(x,Y_BOTTOM,-half+BEVEL_Z),
        Vector3(x,Y_BOTTOM+BEVEL_Y,-half),Vector3(x,Y_TOP-BEVEL_Y,-half)
    ]

static func _add_loft(shell:Node3D)->void:
    var top:=SurfaceTool.new(); top.begin(Mesh.PRIMITIVE_TRIANGLES)
    var side:=SurfaceTool.new(); side.begin(Mesh.PRIMITIVE_TRIANGLES)
    var keel:=SurfaceTool.new(); keel.begin(Mesh.PRIMITIVE_TRIANGLES)
    for i in range(STATIONS.size()-1):
        var x0:float=float(STATIONS[i][0]); var x1:float=float(STATIONS[i+1][0])
        var r0:=_ring(x0,float(STATIONS[i][1])); var r1:=_ring(x1,float(STATIONS[i+1][1]))
        var uv0:=Vector2(0,0); var uv1:=Vector2(1,0); var uv2:=Vector2(1,1); var uv3:=Vector2(0,1)
        _add_face(top,[r0[0],r1[0],r1[1],r0[1]],[uv0,uv1,uv2,uv3])
        _add_face(side,[r0[1],r1[1],r1[2],r0[2]],[uv0,uv1,uv2,uv3])
        _add_face(side,[r0[2],r1[2],r1[3],r0[3]],[uv0,uv1,uv2,uv3])
        _add_face(keel,[r0[3],r1[3],r1[4],r0[4]],[uv0,uv1,uv2,uv3])
        _add_face(keel,[r0[4],r1[4],r1[5],r0[5]],[uv0,uv1,uv2,uv3])
        _add_face(side,[r0[5],r1[5],r1[6],r0[6]],[uv0,uv1,uv2,uv3])
        _add_face(side,[r0[6],r1[6],r1[7],r0[7]],[uv0,uv1,uv2,uv3])
        _add_face(top,[r0[7],r1[7],r1[0],r0[0]],[uv0,uv1,uv2,uv3])
    # End caps close the shell; separate nose/engine plates prevent open cross-sections.
    var aft_cap:=SurfaceTool.new(); aft_cap.begin(Mesh.PRIMITIVE_TRIANGLES)
    var aft_ring:=_ring(float(STATIONS[0][0]),float(STATIONS[0][1]))
    _add_face(aft_cap,aft_ring,[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(1,1),Vector2(0,1),Vector2(0,0),Vector2(0,0),Vector2(0,0)],true)
    _commit(shell,"Hull_Aft_EndCap",aft_cap,_mat("engine_mount_panel"))
    var nose_cap:=SurfaceTool.new(); nose_cap.begin(Mesh.PRIMITIVE_TRIANGLES)
    var nose_ring:=_ring(float(STATIONS.back()[0]),float(STATIONS.back()[1]))
    _add_face(nose_cap,nose_ring,[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(1,1),Vector2(0,1),Vector2(0,0),Vector2(0,0),Vector2(0,0)])
    _commit(shell,"Hull_Nose_EndCap",nose_cap,_mat("nose_panel"))
    _commit(shell,"Hull_Top_PaperPanels",top,_mat("hull_top_panel"))
    _commit(shell,"Hull_Side_FoldPanels",side,_mat("hull_side_panel"))
    _commit(shell,"Hull_Keel_Panels",keel,_mat("hull_bottom_panel"))

static func _add_wing(shell:Node3D,side_sign:float)->void:
    var x0:=WING_ROOT_X0; var x1:=WING_ROOT_X1
    var tx0:=WING_TIP_X0; var tx1:=WING_TIP_X1
    # Wing root is sampled from the same hull profile, with slight overlap to prevent cracks.
    var root0:=_half_width(x0)-0.07; var root1:=_half_width(x1)-0.07
    var tip0:=root0+WING_SPAN; var tip1:=root1+WING_SPAN
    var yt:=1.62; var yb:=yt-WING_THICK
    var p0:=Vector3(x0,yt,side_sign*root0); var p1:=Vector3(x1,yt,side_sign*root1)
    var p2:=Vector3(tx1,yt,side_sign*tip1); var p3:=Vector3(tx0,yt,side_sign*tip0)
    var b0:=Vector3(p0.x,yb,p0.z); var b1:=Vector3(p1.x,yb,p1.z)
    var b2:=Vector3(p2.x,yb,p2.z); var b3:=Vector3(p3.x,yb,p3.z)
    var uv:Array[Vector2]=[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]
    var top:=SurfaceTool.new(); top.begin(Mesh.PRIMITIVE_TRIANGLES)
    _add_face(top,[p0,p1,p2,p3],uv,side_sign<0)
    _commit(shell,"Wing_%s_Top"%("Starboard" if side_sign>0 else "Port"),top,_mat("wing_top_panel"))
    var bottom:=SurfaceTool.new(); bottom.begin(Mesh.PRIMITIVE_TRIANGLES)
    _add_face(bottom,[b3,b2,b1,b0],uv,side_sign>0)
    _commit(shell,"Wing_%s_Bottom"%("Starboard" if side_sign>0 else "Port"),bottom,_mat("wing_bottom_panel"))
    var edge:=SurfaceTool.new(); edge.begin(Mesh.PRIMITIVE_TRIANGLES)
    var tp:Array[Vector3]=[p0,p1,p2,p3]; var bp:Array[Vector3]=[b0,b1,b2,b3]
    for i in range(4):
        var j:=(i+1)%4
        _add_face(edge,[tp[i],tp[j],bp[j],bp[i]],uv)
    _commit(shell,"Wing_%s_FoldedEdges"%("Starboard" if side_sign>0 else "Port"),edge,_mat("fold_edge_strip"))

static func build(root:Node3D)->Node3D:
    var shell:=Node3D.new()
    shell.name="ApolloPaperCraftV2"
    root.add_child(shell)
    _add_loft(shell)
    _add_wing(shell,1.0)
    _add_wing(shell,-1.0)
    return shell
