#include "SARViewTiff.h"
#include <stdlib.h>
#include <string.h>
#include <tiffio.h>

struct SARViewTiff { TIFF *handle; };

SARViewTiff *SARViewTiffOpen(const char *path) {
  TIFF *handle = TIFFOpen(path, "r");
  if (!handle) return NULL;
  SARViewTiff *raster = calloc(1, sizeof(*raster));
  raster->handle = handle;
  return raster;
}

void SARViewTiffClose(SARViewTiff *raster) {
  if (!raster) return;
  TIFFClose(raster->handle);
  free(raster);
}

bool SARViewTiffInfo(SARViewTiff *raster, uint16_t directory, SARViewRasterInfo *out_info) {
  if (!raster || !out_info || !TIFFSetDirectory(raster->handle, directory)) return false;
  memset(out_info, 0, sizeof(*out_info));
  TIFFGetField(raster->handle, TIFFTAG_IMAGEWIDTH, &out_info->width);
  TIFFGetField(raster->handle, TIFFTAG_IMAGELENGTH, &out_info->height);
  TIFFGetFieldDefaulted(raster->handle, TIFFTAG_BITSPERSAMPLE, &out_info->bits_per_sample);
  TIFFGetFieldDefaulted(raster->handle, TIFFTAG_SAMPLESPERPIXEL, &out_info->samples_per_pixel);
  out_info->directory_count = TIFFNumberOfDirectories(raster->handle);
  return out_info->width > 0 && out_info->height > 0;
}

uint16_t SARViewTiffBestOverview(SARViewTiff *raster, uint32_t max_dimension) {
  SARViewRasterInfo info;
  uint16_t best = 0;
  if (!SARViewTiffInfo(raster, 0, &info)) return 0;
  for (uint16_t directory = 0; directory < info.directory_count; directory++) {
    SARViewRasterInfo candidate;
    if (!SARViewTiffInfo(raster, directory, &candidate)) continue;
    if (candidate.width <= max_dimension && candidate.height <= max_dimension) return directory;
    best = directory;
  }
  return best;
}

bool SARViewTiffReadU16(SARViewTiff *raster, uint16_t directory, uint16_t *output, uint64_t output_count) {
  SARViewRasterInfo info;
  if (!SARViewTiffInfo(raster, directory, &info) || info.bits_per_sample != 16 || info.samples_per_pixel != 1) return false;
  const uint64_t expected = (uint64_t)info.width * info.height;
  if (output_count < expected) return false;

  TIFF *tif = raster->handle;
  if (TIFFIsTiled(tif)) {
    uint32_t tile_width = 0, tile_height = 0;
    TIFFGetField(tif, TIFFTAG_TILEWIDTH, &tile_width);
    TIFFGetField(tif, TIFFTAG_TILELENGTH, &tile_height);
    const tmsize_t tile_size = TIFFTileSize(tif);
    uint16_t *tile = _TIFFmalloc(tile_size);
    if (!tile) return false;
    for (uint32_t y = 0; y < info.height; y += tile_height) {
      for (uint32_t x = 0; x < info.width; x += tile_width) {
        const ttile_t index = TIFFComputeTile(tif, x, y, 0, 0);
        if (TIFFReadEncodedTile(tif, index, tile, tile_size) < 0) { _TIFFfree(tile); return false; }
        const uint32_t copy_width = (x + tile_width > info.width) ? info.width - x : tile_width;
        const uint32_t copy_height = (y + tile_height > info.height) ? info.height - y : tile_height;
        for (uint32_t row = 0; row < copy_height; row++) {
          memcpy(output + ((uint64_t)(y + row) * info.width + x), tile + ((uint64_t)row * tile_width), copy_width * sizeof(uint16_t));
        }
      }
    }
    _TIFFfree(tile);
    return true;
  }

  const tmsize_t line_size = TIFFScanlineSize(tif);
  uint16_t *line = _TIFFmalloc(line_size);
  if (!line) return false;
  for (uint32_t y = 0; y < info.height; y++) {
    if (TIFFReadScanline(tif, line, y, 0) < 0) { _TIFFfree(line); return false; }
    memcpy(output + (uint64_t)y * info.width, line, (size_t)info.width * sizeof(uint16_t));
  }
  _TIFFfree(line);
  return true;
}
