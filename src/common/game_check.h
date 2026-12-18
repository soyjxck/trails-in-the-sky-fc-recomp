#ifndef FC_GAME_CHECK_H
#define FC_GAME_CHECK_H

#include <stdint.h>
#include <stdio.h>
#include <string.h>

#define FC_GAME_EXE "ed6_win_DX9.exe"
#define FC_EXE_STAMP 0x632CA5C5u  /* Steam 2022-09-22, tools/run_lift.py */

/* Both desktop hosts are little endian. Read fields with memcpy: the file
 * supplies the PE offset, which need not be aligned or even in the file. */
static int fc_check_game(const char* path) {
    unsigned char head[4096];
    uint32_t nt, stamp = 0;
    FILE* f = fopen(path, "rb");
    if (!f) {
        fprintf(stderr, "Cannot open %s\n", path);
        return 6;
    }
    size_t n = fread(head, 1, sizeof head, f);
    int complete = !fseek(f, 0, SEEK_END) && ftell(f) >= 4023808L;
    fclose(f);
    if (n >= 64 && !memcmp(head, "MZ", 2)) {
        memcpy(&nt, head + 60, 4);
        if (nt <= n - 12 && !memcmp(head + nt, "PE\0\0\x4c\x01", 6))
            memcpy(&stamp, head + nt + 8, 4);
    }
    if (!complete || stamp != FC_EXE_STAMP) {
        fprintf(stderr, "%s is incomplete or not the Steam build of 2022-09-22 "
                "(PE timestamp 0x%08X, wanted 0x%08X).\n", path, stamp, FC_EXE_STAMP);
        return 7;
    }
    return 0;
}

/* RecompLauncher prepare: keep stdout for its protocol. Never fall back to
 * a nearby installation, start the game, or touch saves during setup. */
static int fc_prepare(const char* dir, size_t capacity) {
    char path[4096];
    int n = snprintf(path, sizeof path, "%s/" FC_GAME_EXE, dir);
    int rc = !*dir || n < 0 || (size_t)n >= capacity || (size_t)n >= sizeof path
             ? 6 : fc_check_game(path);
    if (rc == 6)
        puts("wrong-input game Choose the Steam folder containing " FC_GAME_EXE ".");
    else if (rc == 7)
        puts("wrong-input game Update Trails in the Sky FC and verify its files in Steam. "
             "The 2022-09-22 build is required.");
    return rc;
}

#endif
