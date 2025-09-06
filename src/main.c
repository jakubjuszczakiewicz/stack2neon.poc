/* Copyright (c) 2025 Krypto-IT Jakub Juszczakiewicz
 * All rights reserved.
 */

#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <time.h>
#include <math.h>
#include "version.h"

#include "reference.h"

#define TEST_COUNT 10
#define TEST_SIZE  (1024 * 1024)

uint64_t getnow(void)
{
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (ts.tv_sec * 1000000000LLU) + ts.tv_nsec;
}

void speedtest(uint8_t * data, size_t len)
{
  double warm = 0;
  for (size_t i = 0; i < 1000; i++)
    warm += sqrt(i);

  uint8_t output_asm[64], output_c[64];
  memset(output_asm, 0, 64);
  memset(output_c, 0, 64);

  uint64_t tasm = 0, tc = 0;

  for (size_t j = 0; j < TEST_COUNT; j++) {
    uint64_t t1 = getnow();
    for (size_t i = 0; i < TEST_SIZE; i += 64) {
      kit_sha512_iterate_asm((uint64_t *)output_asm, (uint64_t *)data);
    }
    uint64_t t2 = getnow();
    for (size_t i = 0; i < TEST_SIZE; i += 64) {
      kit_sha512_iterate_c((uint64_t *)output_c, (uint64_t *)data);
    }
    uint64_t t3 = getnow();
    tasm += t2 - t1;
    tc += t3 - t2;
  }

  printf("asm: %lld\nc:   %lld\n", tasm, tc);
  double p = (double)(tasm) / (double)(tc);
  printf("%:   %f\n", (1. - p) * 100.);
  printf("cmp: %u\n", memcmp(output_asm, output_c, 64));
}

int main(int argc, char * argv[])
{
  uint8_t * data = malloc(TEST_SIZE);
  FILE * f = fopen("/dev/urandom", "rb");
  fread(data, sizeof(TEST_SIZE), 1, f);
  fclose(f);
  speedtest(data, TEST_SIZE);
  free(data);

  /*uint64_t output_asm[8] = { 33, 34, 35, 36, 37, 38, 39, 40 };
  uint64_t output_c[8] = { 33, 34, 35, 36, 37, 38, 39, 40 };
  uint64_t data[16] = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16};

  FILE * f = fopen("/dev/urandom", "rb");
  fread(data, sizeof(data), 1, f);
  fread(output_asm, sizeof(output_asm), 1, f);
  fclose(f);
  memcpy(output_c, output_asm, sizeof(output_c));

  kit_sha512_iterate_c(output_c, data);
  kit_sha512_iterate_asm(output_asm, data);

  printf("%u\n", memcmp(output_c, output_asm, sizeof(output_c)));*/

  return 0;
}
