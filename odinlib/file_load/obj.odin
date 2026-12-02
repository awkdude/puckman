package file_load

import "core:os"
import "core:mem"
import "core:log"
import "core:strconv"
import "core:strings"
import "base:runtime"
import "base:intrinsics"
import "../util"

// Set true to log
when true { 
    obj_debug :: log.debug
} else {
    obj_debug :: proc(_: ..any, sep := "", location := #caller_location) {}
}

OBJ_Vertex :: struct {
    position, normal: util.vec3f,
    tex_coords: util.vec2f,
}

OBJ_Mesh :: struct {
    vertices: [dynamic]OBJ_Vertex,
    indices: [dynamic]u32,
    // textures: [dynamic; 8]Texture,
}

OBJ_Model :: struct {
    meshes: [dynamic]OBJ_Mesh,
}

load_obj :: proc(path: string, allocator := context.allocator) -> (OBJ_Mesh, bool) {
    data, file_err := os.read_entire_file_from_path(path, allocator)
    if file_err != nil {
        return {}, false
    }
    defer delete(data)
    scanner: util.Scanner
    util.scanner_init(&scanner, cast(string)data)
    positions: [dynamic]util.vec3f
    defer delete(positions)
    normals: [dynamic]util.vec3f
    defer delete(normals)
    uvs: [dynamic]util.vec2f
    defer delete(uvs)
    vertices: [dynamic]OBJ_Vertex
    for {
        if first_char := util.scanner_peek_char(&scanner) or_break; first_char == '#' {
            util.scanner_goto_next_line(&scanner)
            continue
        }
        command := util.scanner_next_word(&scanner) or_break
        switch command.str {
        case "mtllib":
            log.debug("material path:", util.scanner_next_word(&scanner) or_break)
        case "o":
            log.debug("object name:", util.scanner_next_word(&scanner) or_break)
        case "v":
            lex: util.Lexeme
            lex = util.scanner_next_word(&scanner) or_break
            x := strconv.parse_f32(lex.str) or_break
            lex = util.scanner_next_word(&scanner) or_break
            y := strconv.parse_f32(lex.str) or_break
            lex = util.scanner_next_word(&scanner) or_break
            z := strconv.parse_f32(lex.str) or_break
            v := util.vec3f{x, y, z}
            append(&positions, v)
            log.debug("Vertex:", v)
        case "vn":
            lex: util.Lexeme
            lex = util.scanner_next_word(&scanner) or_break
            x := strconv.parse_f32(lex.str) or_break
            lex = util.scanner_next_word(&scanner) or_break
            y := strconv.parse_f32(lex.str) or_break
            lex = util.scanner_next_word(&scanner) or_break
            z := strconv.parse_f32(lex.str) or_break
            n := util.vec3f{x, y, z}
            append(&normals, n)
            log.debug("Normal:", n)
        case "vt":
            lex: util.Lexeme
            lex = util.scanner_next_word(&scanner) or_break
            x := strconv.parse_f32(lex.str) or_break
            lex = util.scanner_next_word(&scanner) or_break
            y := strconv.parse_f32(lex.str) or_break
            // lex = scanner_next_word(&scanner) or_break
            // z := strconv.parse_f32(lex.str) or_break
            uv := util.vec2f{x, y}
            append(&uvs, uv)
            log.debug("Tex coord:", uv)
        case "f": 
            verts: [4]OBJ_Vertex
            for i in 0..<4 {
                buf: [4]string
                lex := util.scanner_next_word(&scanner) or_break
                refs := util.string_split_into_buf(lex.str, "/", buf[:])
                pos_idx := strconv.parse_int(refs[0]) or_break
                verts[i].position = positions[pos_idx-1]
                uv_idx, norm_idx: int
                if len(refs) >= 2 {
                    uv_idx = strconv.parse_int(refs[1]) or_break
                    verts[i].tex_coords = uvs[uv_idx-1]
                }
                if len(refs) >= 3 {
                    norm_idx = strconv.parse_int(refs[2]) or_break
                    verts[i].normal = normals[norm_idx-1]
                }
            }
            // Assumes winding order is CCW
            append(
                &vertices,
                verts[0],
                verts[1],
                verts[2],
                verts[0],
                verts[2],
                verts[3],
            )
        }
        
    }
    log.debug("Num vertices:", len(vertices))
    return OBJ_Mesh{vertices=vertices}, true

}
