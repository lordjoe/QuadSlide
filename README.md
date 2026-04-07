# QuadSlide

A parametric OpenSCAD system for mounting adaptive tools to a wheelchair or wrist brace.
Two parts — a female receiver plate and a male slide attachment — lock together with a
90-degree twist and a magnet snap.  The same slide_attach() neck appears on every tool
holder, so tools swap out in seconds without tools or screws.

---

## How it works

```
    slide_attach (male)           slide_holder (female)
    ┌──────────────┐              ┌──────────────────────┐
    │    lip       │   →  slot →  │  T-slot  ┊  lock     │
    │    neck      │   →  entry → │  pocket  ┊  pocket   │
    │    base      │              └──────────────────────┘
    └──────────────┘
```

1. Insert `slide_attach` into the open (-Y) end of `slide_holder`.
2. Push to the +Y stop.
3. Rotate 90 degrees — the flange drops into the cross-pocket and the magnet snaps.
4. To remove: twist back and pull.

The T-slot cross-section (wide lower cavity + narrow neck passage) captures the flange
on all sides so the tool cannot pull straight out.  The cross-pocket at the far end
prevents rotation when locked.  An angled approach ramp at the entry end guides the
slide_attach in without precise alignment.

---

## File overview

| File | Purpose |
|---|---|
| `common_params.scad` | Shared constants (plate dimensions, thread helpers) |
| `geom_helpers.scad` | Utility geometry (roundedcube, screw, etc.) |
| `slide_holder.scad` | Core T-slot receiver plate and male slide piece |
| `new_holder.scad` | Five cylindrical tool holders (brush, fork, push, knife, pod) |
| `wristbrace.scad` | Wrist-mount plate and ergonomic brace band |
| `toothbrush_holder.scad` | Dedicated toothbrush holder variant |
| `joint.scad` | Hirth-joint rotary connector (angle-locking pivot) |
| `PrintAll.scad` | Renders every final part arranged on the print bed |

---

## Printable parts

### From `slide_holder.scad`
- **`slide_holder()`** — female receiver plate, 40×50×10 mm.  Mount to any flat surface
  with four #6 screws.  Print flat (Z up).
- **`attach_print()`** — male slide piece, 20×20 mm cross-section.  Glue or screw to the
  back of any tool holder body.  Print standing up (Z = height direction).

### From `new_holder.scad`
All five holders are printed standing upright.  Each has a `slide_attach()` neck on the
side and two #8 clamping screws at 20% and 80% of height.

| Module | Tool | Slot type |
|---|---|---|
| `brush_holder()` | Brush | 17 mm bore through center |
| `fork_holder()` | Fork | Box slot at 0 degrees |
| `push_holder()` | Push rod | 6 mm bore through center |
| `knife_holder()` | Knife | Box slot rotated 90 degrees |
| `pod_holder()` | Pod/tube | Same as push_holder |

### From `wristbrace.scad`
- **`holder_plate()`** — flat mounting plate with countersunk strap holes.  Attaches the
  slide_holder to a wrist splint.
- **`brace()`** — sine-wave swept wrist band (120 mm long, 80 mm wide) with two strap
  slots and a rectangular cutout so the slide_holder plate sits flush against the arm.

---

## Key parameters (in `slide_holder.scad`)

| Parameter | Default | Notes |
|---|---|---|
| `width` | 19.8 mm | Slide flange and slot width |
| `gap` | 2.8 mm | Neck-zone height / travel clearance |
| `indent` | 2 mm | How much narrower the neck is vs the flange, per side |
| `lip_height` | 3.5 mm | Flange thickness |
| `plate_width` | 40 mm | Receiver plate X extent |
| `plate_depth` | 50 mm | Receiver plate Y extent |
| `plate_thick` | 10 mm | Receiver plate Z thickness |
| `magnet_diameter` | 8 mm | N52 disc magnet (8 mm × 2.8 mm) |

---

## Printing tips

- All parts in **PLA or PETG**, 0.2 mm layer height, 4 perimeters, 30% infill.
- `slide_holder` and `holder_plate` — print flat.  No supports needed.
- Tool holders — print standing upright.  The slide_attach neck may need a small brim.
- `brace` — print on its side (the sine-wave face faces up).  Supports may be needed
  under the strap slots.
- Magnet: 8 mm diameter × 2.8 mm N52 disc.  Press-fit into pocket; no glue needed.

---

## PrintAll.scad

Open `PrintAll.scad` in OpenSCAD to render every final part at once:

```openscad
print_all = true;   // renders everything
// or selectively:
print_all          = false;
print_slide_holder = true;
print_attach       = true;
```

Layout:
- **Row 0** — slide_holder, attach_print, holder_plate
- **Row 1** — brush_holder, fork_holder, push_holder, knife_holder, pod_holder
- **Row 2** — brace (large, laid on side)

---

## STL files

Pre-exported STLs are in the `stl files/` directory:

| STL | Part |
|---|---|
| `slide_holder.stl` | Female receiver plate |
| `toothbrush_holder.stl` | Toothbrush holder body |
| `toothbrush_attach.stl` | Toothbrush slide_attach |
| `toothbrush_rest.stl` | Resting cradle for toothbrush holder |
| `button_on.stl` | Assistive button-press tool |
| `hirth.stl` | Hirth-joint pivot connector |
| `plates.stl` | Batch of mounting plates |

---

## Repository

GitHub: [lordjoe/QuadSlide](https://github.com/lordjoe/QuadSlide)
