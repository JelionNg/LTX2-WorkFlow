#!/usr/bin/env python3
"""Static reference sheet → video for ICLoraPipeline (matches HF Space _sheet_to_video)."""
from __future__ import annotations

import argparse
import sys
import tempfile
from pathlib import Path

import av
import numpy as np
from PIL import Image

IMAGE_SUFFIXES = {".png", ".jpg", ".jpeg", ".webp", ".bmp", ".tif", ".tiff"}
VIDEO_SUFFIXES = {".mp4", ".mov", ".mkv", ".webm", ".avi", ".m4v"}


def sheet_image_to_video(
    image_path: str,
    width: int,
    height: int,
    num_frames: int,
    fps: float,
    output_path: str | None = None,
) -> str:
    """Repeat a static sheet image into num_frames, write H.264 mp4."""
    im = Image.open(image_path).convert("RGB").resize((width, height), Image.LANCZOS)
    frame = np.asarray(im)

    if output_path is None:
        fd, output_path = tempfile.mkstemp(suffix=".mp4", prefix="ltx_ref_sheet_")
        import os

        os.close(fd)

    container = av.open(output_path, mode="w")
    try:
        stream = container.add_stream("libx264", rate=int(round(fps)))
        stream.width = width
        stream.height = height
        stream.pix_fmt = "yuv420p"
        for _ in range(num_frames):
            video_frame = av.VideoFrame.from_ndarray(frame, format="rgb24")
            for packet in stream.encode(video_frame):
                container.mux(packet)
        for packet in stream.encode(None):
            container.mux(packet)
    finally:
        container.close()

    return output_path


def resolve_reference_video(
    path: str,
    width: int,
    height: int,
    num_frames: int,
    fps: float,
    output_path: str | None = None,
) -> tuple[str, bool]:
    """Return (video_path, is_temp). Images are converted; videos pass through."""
    suffix = Path(path).suffix.lower()
    if suffix in VIDEO_SUFFIXES:
        return str(Path(path).resolve()), False
    if suffix in IMAGE_SUFFIXES:
        out = sheet_image_to_video(path, width, height, num_frames, fps, output_path)
        return out, True
    raise SystemExit(f"不支持的参考文件类型: {path}（请用图片或视频）")


def main() -> None:
    parser = argparse.ArgumentParser(description="Convert static sheet image to reference mp4.")
    parser.add_argument("input", help="Reference sheet image or video path")
    parser.add_argument("--width", type=int, default=768)
    parser.add_argument("--height", type=int, default=448)
    parser.add_argument("--num-frames", type=int, default=121)
    parser.add_argument("--fps", type=float, default=24.0)
    parser.add_argument("--output", default=None, help="Output mp4 (images only; default: temp file)")
    args = parser.parse_args()

    video_path, is_temp = resolve_reference_video(
        args.input,
        args.width,
        args.height,
        args.num_frames,
        args.fps,
        args.output,
    )
    # stdout: path<TAB>is_temp(0|1)
    print(f"{video_path}\t{1 if is_temp else 0}")


if __name__ == "__main__":
    main()
