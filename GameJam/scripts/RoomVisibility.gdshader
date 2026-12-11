shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform vec2 room_points[512];
uniform int room_starts[16];
uniform int room_counts[16];
uniform int room_count = 0;

bool point_in_polygon(vec2 p, int start, int count) {
    bool inside = false;

    for (int i = 0; i < 32; i++) {
        if (i >= count) {
            break;
        }

        int j = (i + 1) % count;

        vec2 a = room_points[start + i];
        vec2 b = room_points[start + j];

        if ((a.y > p.y) != (b.y > p.y)) {
            float intersection_x =
                (b.x - a.x) * (p.y - a.y) /
                (b.y - a.y) + a.x;

            if (p.x < intersection_x) {
                inside = !inside;
            }
        }
    }

    return inside;
}

void fragment() {
    bool visible = false;

    for (int r = 0; r < 16; r++) {
        if (r >= room_count) {
            break;
        }

        if (point_in_polygon(
            SCREEN_UV,
            room_starts[r],
            room_counts[r]
        )) {
            visible = true;
            break;
        }
    }

    // Sichtbare Bereiche vollständig transparent,
    // alle anderen Bereiche schwarz.
    COLOR = vec4(0.0, 0.0, 0.0, visible ? 0.0 : 0.75);
}
