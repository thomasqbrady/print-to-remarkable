#!/usr/bin/env python3
"""Resize a PDF to fit the reMarkable 2 screen dimensions.

Ensures the full page content is visible with no cropping by scaling
the content and creating a new page at the exact target size.
"""

import sys

from pypdf import PdfReader, PdfWriter, Transformation

# reMarkable 2: 1404x1872 px @ 226 DPI
# In PDF points (72 DPI): 447 x 596 pts
# Leave a small margin (10pt each side) for the reMarkable UI chrome
MARGIN = 10
RM_WIDTH = 447.0
RM_HEIGHT = 596.0
CONTENT_WIDTH = RM_WIDTH - (2 * MARGIN)
CONTENT_HEIGHT = RM_HEIGHT - (2 * MARGIN)


def resize_pdf(input_path, output_path):
    reader = PdfReader(input_path)
    writer = PdfWriter()

    for page in reader.pages:
        orig_w = float(page.mediabox.width)
        orig_h = float(page.mediabox.height)

        # Calculate scale to fit content area (preserving aspect ratio)
        scale = min(CONTENT_WIDTH / orig_w, CONTENT_HEIGHT / orig_h)

        # Only downscale, never upscale
        if scale >= 1.0:
            writer.add_page(page)
            continue

        new_w = orig_w * scale
        new_h = orig_h * scale

        # Center the scaled content on the reMarkable-sized page
        offset_x = (RM_WIDTH - new_w) / 2
        offset_y = (RM_HEIGHT - new_h) / 2

        # Apply: scale then translate to center
        page.add_transformation(
            Transformation()
            .scale(scale, scale)
            .translate(offset_x, offset_y)
        )

        # Set all page boxes to the reMarkable dimensions
        page.mediabox.lower_left = (0, 0)
        page.mediabox.upper_right = (RM_WIDTH, RM_HEIGHT)
        page.cropbox.lower_left = (0, 0)
        page.cropbox.upper_right = (RM_WIDTH, RM_HEIGHT)
        if hasattr(page, "trimbox"):
            page.trimbox.lower_left = (0, 0)
            page.trimbox.upper_right = (RM_WIDTH, RM_HEIGHT)

        writer.add_page(page)

    with open(output_path, "wb") as f:
        writer.write(f)


if __name__ == "__main__":
    if len(sys.argv) != 3:
        print(f"Usage: {sys.argv[0]} input.pdf output.pdf", file=sys.stderr)
        sys.exit(1)
    resize_pdf(sys.argv[1], sys.argv[2])
