#!/usr/bin/env python3
"""Convert source art into WoW-compatible uncompressed 32-bit BGRA .tga textures.

WoW requires power-of-two dimensions and uncompressed (type 2) 32-bit TGA files.
Uses ffmpeg for Lanczos scaling and raw RGBA decoding, then writes clean
top-left-origin 32-bit BGRA TGA files.
"""
from collections import deque
import os
import struct
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ART_DIR = os.path.join(ROOT, "art")
MEDIA_DIR = os.path.join(ROOT, "Media")
RELEASE_DIR = os.path.join(ROOT, "release")


def decode_rgba(src_path: str, width: int, height: int, crop: str = None) -> bytearray:
    vf_parts = []
    if crop:
        vf_parts.append(f"crop={crop}")
    vf_parts.append(f"scale={width}:{height}:flags=lanczos")
    cmd = [
        "ffmpeg",
        "-y",
        "-v",
        "error",
        "-i",
        src_path,
        "-vf",
        ",".join(vf_parts),
        "-f",
        "rawvideo",
        "-pix_fmt",
        "rgba",
        "-",
    ]
    raw = subprocess.check_output(cmd)
    expected = width * height * 4
    if len(raw) != expected:
        raise RuntimeError(f"Expected {expected} bytes from ffmpeg, got {len(raw)}")
    return bytearray(raw)


def probe_dimensions(src_path: str):
    cmd = [
        "ffprobe",
        "-v",
        "error",
        "-select_streams",
        "v:0",
        "-show_entries",
        "stream=width,height",
        "-of",
        "csv=p=0:s=x",
        src_path,
    ]
    out = subprocess.check_output(cmd).decode().strip()
    w, h = out.split("x")
    return int(w), int(h)


def process_crest(src_path: str, size: int = 256) -> bytearray:
    """Tightly crop the medallion from its black canvas, scale to 256x256,
    and flood-fill outer black pixels to clean anti-aliased transparency."""
    orig_w, orig_h = probe_dimensions(src_path)
    # Decode at 512x512 first to detect exact bounding box cleanly
    scan_sz = 512
    scan = decode_rgba(src_path, scan_sz, scan_sz)

    min_x, min_y = scan_sz, scan_sz
    max_x, max_y = 0, 0
    for y in range(scan_sz):
        row = y * scan_sz * 4
        for x in range(scan_sz):
            i = row + x * 4
            if max(scan[i], scan[i + 1], scan[i + 2]) > 24:
                if x < min_x: min_x = x
                if y < min_y: min_y = y
                if x > max_x: max_x = x
                if y > max_y: max_y = y

    # Square bounding box with 2% breathing room so rim notches aren't clipped
    bw = max_x - min_x + 1
    bh = max_y - min_y + 1
    side = int(max(bw, bh) * 1.03)
    cx = (min_x + max_x) / 2.0
    cy = (min_y + max_y) / 2.0
    sx = max(0, int(round((cx - side / 2.0) * orig_w / scan_sz)))
    sy = max(0, int(round((cy - side / 2.0) * orig_h / scan_sz)))
    crop_w = min(orig_w - sx, int(round(side * orig_w / scan_sz)))
    crop_h = min(orig_h - sy, int(round(side * orig_h / scan_sz)))
    crop_side = min(crop_w, crop_h)

    rgba = decode_rgba(src_path, size, size, crop=f"{crop_side}:{crop_side}:{sx}:{sy}")

    # Flood-fill from the 4 corners through dark background pixels
    visited = bytearray(size * size)
    is_bg = bytearray(size * size)
    q = deque()
    for sx0, sy0 in ((0, 0), (size - 1, 0), (0, size - 1), (size - 1, size - 1)):
        idx = sy0 * size + sx0
        visited[idx] = 1
        q.append((sx0, sy0))

    while q:
        x, y = q.popleft()
        p = y * size + x
        off = p * 4
        if max(rgba[off], rgba[off + 1], rgba[off + 2]) <= 26:
            is_bg[p] = 1
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < size and 0 <= ny < size:
                    np = ny * size + nx
                    if not visited[np]:
                        visited[np] = 1
                        q.append((nx, ny))

    # Set background pixels transparent and soften 1px border for anti-aliasing
    for y in range(size):
        for x in range(size):
            p = y * size + x
            off = p * 4
            if is_bg[p]:
                rgba[off] = 0
                rgba[off + 1] = 0
                rgba[off + 2] = 0
                rgba[off + 3] = 0
            else:
                # Count transparent neighbors among 8-connected pixels
                bg_neighbors = 0
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        if dx == 0 and dy == 0:
                            continue
                        nx, ny = x + dx, y + dy
                        if 0 <= nx < size and 0 <= ny < size and is_bg[ny * size + nx]:
                            bg_neighbors += 1
                if bg_neighbors > 0:
                    lum = max(rgba[off], rgba[off + 1], rgba[off + 2])
                    # Soften dark anti-aliased fringe against black
                    alpha_factor = min(1.0, max(0.15, (lum - 18) / 70.0))
                    rgba[off + 3] = int(round(255 * alpha_factor))
    return rgba


def process_banner(src_path: str, width: int = 512, height: int = 128) -> bytearray:
    """Assemble a seamless 512x128 header banner keeping sharp top/bottom bronze trim
    and corner rivets intact, with smooth vertical cross-fading across the leather."""
    full_h = 288
    full = decode_rgba(src_path, width, full_h)
    row_bytes = width * 4
    out = bytearray(width * height * 4)

    # Top 26 rows = top frame/rivets, bottom 26 rows = bottom frame/rivets,
    # interior rows smoothly sampled from the middle leather band (rows 26..262)
    border = 26
    inner_h = height - 2 * border
    src_inner_start = border
    src_inner_h = full_h - 2 * border

    # Copy crisp top & bottom bronze trim + corner rivets verbatim
    out[0 : border * row_bytes] = full[0 : border * row_bytes]
    out[(height - border) * row_bytes : height * row_bytes] = full[(full_h - border) * row_bytes : full_h * row_bytes]

    # Bilinearly compress only the leather interior vertically so there is ZERO seam
    for y in range(inner_h):
        src_yf = src_inner_start + (y + 0.5) * (src_inner_h / inner_h) - 0.5
        y0 = max(src_inner_start, min(full_h - border - 1, int(src_yf)))
        y1 = min(full_h - border - 1, y0 + 1)
        t = src_yf - y0
        it = 1.0 - t
        dst_off = (border + y) * row_bytes
        r0 = y0 * row_bytes
        r1 = y1 * row_bytes
        for i in range(row_bytes):
            out[dst_off + i] = int(round(full[r0 + i] * it + full[r1 + i] * t))
    return out


def write_tga_32(dst_tga: str, width: int, height: int, rgba: bytearray) -> None:
    os.makedirs(os.path.dirname(dst_tga), exist_ok=True)
    header = struct.pack(
        "<BBBHHBHHHHBB",
        0,       # id_length
        0,       # color_map_type
        2,       # image_type: uncompressed true-color
        0, 0, 0, # color_map_spec
        0, 0,    # x_origin, y_origin
        width,
        height,
        32,      # pixel_depth
        0x28,    # top-left origin + 8-bit alpha
    )
    bgra = bytearray(len(rgba))
    bgra[0::4] = rgba[2::4]
    bgra[1::4] = rgba[1::4]
    bgra[2::4] = rgba[0::4]
    bgra[3::4] = rgba[3::4]

    with open(dst_tga, "wb") as f:
        f.write(header)
        f.write(bgra)


def main() -> int:
    crest_src = os.path.join(ART_DIR, "crest.jpg")
    parch_src = os.path.join(ART_DIR, "parchment_bg.jpg")
    banner_src = os.path.join(ART_DIR, "header_banner.jpg")

    for p in (crest_src, parch_src, banner_src):
        if not os.path.exists(p):
            print(f"MISSING: {p}", file=sys.stderr)
            return 1

    crest_rgba = process_crest(crest_src, 256)
    write_tga_32(os.path.join(MEDIA_DIR, "crest.tga"), 256, 256, crest_rgba)

    parch_rgba = decode_rgba(parch_src, 512, 512)
    write_tga_32(os.path.join(MEDIA_DIR, "parchment_bg.tga"), 512, 512, parch_rgba)

    banner_rgba = process_banner(banner_src, 512, 128)
    write_tga_32(os.path.join(MEDIA_DIR, "header_banner.tga"), 512, 128, banner_rgba)

    for name in ("crest.tga", "parchment_bg.tga", "header_banner.tga"):
        dst = os.path.join(MEDIA_DIR, name)
        print(f"OK: {dst} ({os.path.getsize(dst)} bytes)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
