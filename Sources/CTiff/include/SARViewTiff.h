#pragma once

#include <stdbool.h>
#include <stdint.h>

typedef struct SARViewTiff SARViewTiff;

typedef struct {
  uint32_t width;
  uint32_t height;
  uint16_t bits_per_sample;
  uint16_t samples_per_pixel;
  uint16_t directory_count;
} SARViewRasterInfo;

SARViewTiff *SARViewTiffOpen(const char *path);
void SARViewTiffClose(SARViewTiff *raster);
bool SARViewTiffInfo(SARViewTiff *raster, uint16_t directory, SARViewRasterInfo *out_info);
uint16_t SARViewTiffBestOverview(SARViewTiff *raster, uint32_t max_dimension);
bool SARViewTiffReadU16(SARViewTiff *raster, uint16_t directory, uint16_t *output, uint64_t output_count);
