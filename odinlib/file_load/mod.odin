package file_load

import "../util"
import "core:os"
import "core:strings"
import "core:log"
import stbi "vendor:stb/image"

Pixmap :: util.Pixmap

load_images :: proc(
    paths: [$N]string,
    pixel_format: util.Pixel_Format,
    allocator := context.allocator) -> ([N]Pixmap, Maybe(int))
{
    pixmaps: [N]Pixmap
    for path, i in paths {
        pixmap, load_ok := load_image(path, pixel_format, allocator)
        if load_ok {
            pixmaps[i] = pixmap
        } else {
            return {}, i
        }
    }
    return pixmaps, nil
}

// FIXME: use core:image instead of stbi
load_image :: proc(
    path: string,
    pixel_format: util.Pixel_Format,
    allocator := context.allocator) -> (Pixmap, bool)
{
    file_ext := os.ext(path)
    switch file_ext {
    case ".png":
        return load_png(path, pixel_format, allocator)
    case ".bmp":
        return load_bmp(path, pixel_format, allocator)
    case ".qoi":
        return load_qoi(path, pixel_format, allocator)
    }
    pixmap: Pixmap
    load_ok: bool
    pixmap, load_ok = load_qoi(path, pixel_format, allocator)
    if load_ok {
        return pixmap, load_ok
    }
    pixmap, load_ok = load_png(path, pixel_format, allocator)
    if load_ok {
        return pixmap, load_ok
    }
    pixmap, load_ok = load_bmp(path, pixel_format, allocator)
    if load_ok {
        return pixmap, load_ok
    }
    // Might be useful later idk... 
    when false {
        log.warn(file_ext, "loader not supported. Falling back to stb/image loader. Row alignment issues may arise!")
        w, h, num_channels: i32
        pixel_data := stbi.load(
            strings.clone_to_cstring(path, context.temp_allocator),
            &pixmap.w,
            &pixmap.h,
            &num_channels,
            pixel_format.bytes_per_pixel
        )
        // TODO: Swizzle pixel channels
        pixmap = Pixmap {
            pixels=pixel_data,
            w=w,
            h=h,
            pitch=w*num_channels,
            format=pixel_format,
        }
    }
    return {}, false
}
