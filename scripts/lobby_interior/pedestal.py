"""One-stud-per-unit Deploy Now assembly shared by Blender and the native import."""

import math

ORIGIN = (0, -10.45, 0)
PREFIX = "P36_Deploy"
SIGN_TEXT = "Deploy Now"
SIGN_FACE = PREFIX + "SignFace"
SIGN_LETTERS = PREFIX + "SignText | raised letters"
SIGN_ARROW = PREFIX + "SignArrow"
SIGN_INK = PREFIX + "SignIvory"
FINISHES = {
    "DarkEnamel": ("1d3035", "SmoothPlastic", .32, .05),
    "SatinBrass": ("b38b49", "Metal", .37, .65),
    "SignalRed": ("dc252d", "SmoothPlastic", .27, 0),
}
# All centers and extents are relative to a floor-level pivot. The face plaque
# identifies the room-facing (+Y) side in Blender and -Z in Roblox.
PIECES = (
    ("Foot", "Block", (0, 0, .17), (3.2, 2.85, .34), "DarkEnamel"),
    ("FootTrim", "Block", (0, 0, .37), (2.95, 2.60, .12), "SatinBrass"),
    ("Column", "Block", (0, 0, 1.83), (2.45, 2.06, 2.8), "DarkEnamel"),
    ("FacePlaque", "Block", (0, 1.05, 2.56), (1.55, .06, .47), "SatinBrass"),
    ("Top", "Block", (0, 0, 3.32), (2.9, 2.48, .24), "SatinBrass"),
    ("Collar", "Cylinder", (0, 0, 3.57), (1.62, 1.62, .26), "DarkEnamel"),
    ("Stem", "Cylinder", (0, 0, 3.76), (.91, .91, .18), "SignalRed"),
    ("Cap", "Cylinder", (0, 0, 3.94), (1.91, 1.91, .22), "SignalRed"),
    ("Crown", "Ball", (0, 0, 4.03), (1.91, 1.91, .42), "SignalRed"),
    ("SignFrame", "Block", (-4.85, -2.1, 4.48), (5.2, .35, 1.53), "SatinBrass"),
    ("SignFace", "Block", (-4.85, -1.9, 4.48), (5.02, .08, 1.36), "DarkEnamel"),
)


def layout():
    """Catalog the approved placement and native-supported art shapes."""
    return {
        "floor_pivot_blender": list(ORIGIN),
        "front_blender": [0, 1, 0],
        "anchor_blender": [0, ORIGIN[1] + .72, 4.32],
        "wall_sign": {
            "face": SIGN_FACE, "text": SIGN_TEXT, "arrow": "←",
            "arrow_direction_blender": [1, 0, 0],
            "letter_mesh": SIGN_LETTERS, "arrow_mesh": SIGN_ARROW, "ink_srgb": "fff0cd",
        },
        "pieces": [
            {
                "name": PREFIX + name,
                "shape": shape,
                "center_blender": [round(base + local, 6) for base, local in zip(ORIGIN, center)],
                "size_studs": list(size),
                "finish": finish,
                "srgb": FINISHES[finish][0],
                "roblox_material": FINISHES[finish][1],
            }
            for name, shape, center, size, finish in PIECES
        ],
    }


def build_blender():
    """Create individually editable meshes and materials under the lobby pivot."""
    import bpy
    import atelier as a

    a.section("Main saloon")
    for name, (color, _, roughness, metallic) in FINISHES.items():
        a.mat(PREFIX + name, color, roughness, metallic)

    for row in layout()["pieces"]:
        shape = row["shape"]
        if shape == "Block":
            bpy.ops.mesh.primitive_cube_add(size=1)
        elif shape == "Cylinder":
            bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=.5, depth=1)
        else:
            bpy.ops.mesh.primitive_uv_sphere_add(segments=32, ring_count=16, radius=.5)

        temporary = bpy.context.object
        mesh = temporary.data
        mesh.name = row["name"]
        for vertex in mesh.vertices:
            for axis, extent in enumerate(row["size_studs"]):
                vertex.co[axis] *= extent
        for face in mesh.polygons:
            face.use_smooth = shape == "Ball" or (shape == "Cylinder" and len(face.vertices) == 4)
        mesh.materials.append(a.materials[PREFIX + row["finish"]])
        bpy.data.objects.remove(temporary, do_unlink=True)
        a.attach(row["name"], mesh, row["center_blender"])

    a.mat(SIGN_INK, layout()["wall_sign"]["ink_srgb"], .38)
    letters = a.textmesh(PREFIX + "SignText", SIGN_TEXT, (-5.29, -12.29, 4.48), .74, SIGN_INK, 3.52, math.pi)
    for vertex in letters.data.vertices:
        for axis, scale in enumerate(letters.scale):
            vertex.co[axis] *= scale
    letters.scale = (1, 1, 1)
    # The board sits to the viewer's right of the pedestal. In Blender, its
    # room-facing side reads +X as screen-left, toward the red cap.
    outline = ((.40, 0), (.04, .29), (.04, .12), (-.38, .12),
               (-.38, -.12), (.04, -.12), (.04, -.29))
    vertices = [(x, 0, z) for x, z in reversed(outline)]
    arrow = bpy.data.meshes.new(SIGN_ARROW)
    arrow.from_pydata(vertices, [], [tuple(range(len(vertices)))])
    arrow.materials.append(a.materials[SIGN_INK])
    a.attach(SIGN_ARROW, arrow, (-3.03, -12.30, 4.48))
