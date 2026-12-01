#import <Foundation/Foundation.h>
#include <string.h>
#include <sys/sysctl.h>

// Fortnite's ConfigRules (SRC_TotalPhysicalGB) and UE's FPlatformMemory read
// total RAM. Report at least 8 GB through every path UE uses on Apple platforms.
static const uint64_t kSpoofedRAM = 8ULL * 1024 * 1024 * 1024;

static void spoofMem(void *oldp, size_t *oldlenp) {
    if (!oldp || !oldlenp) return;
    if (*oldlenp == sizeof(uint64_t)) {
        uint64_t *v = (uint64_t *)oldp;
        if (*v < kSpoofedRAM) *v = kSpoofedRAM;
    } else if (*oldlenp == sizeof(uint32_t)) {
        // HW_PHYSMEM is 32-bit and saturates; report the max.
        *(uint32_t *)oldp = UINT32_MAX;
    }
}

%hook NSProcessInfo

- (unsigned long long)physicalMemory {
    unsigned long long real = %orig;
    return real < kSpoofedRAM ? kSpoofedRAM : real;
}

%end

%hookf(int, sysctl, int *name, u_int namelen, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    int ret = %orig;
    if (ret == 0 && namelen >= 2 && name[0] == CTL_HW && (name[1] == HW_MEMSIZE || name[1] == HW_PHYSMEM)) {
        spoofMem(oldp, oldlenp);
    }
    return ret;
}

%hookf(int, sysctlbyname, const char *name, void *oldp, size_t *oldlenp, void *newp, size_t newlen) {
    int ret = %orig;
    if (ret == 0 && name && (!strcmp(name, "hw.memsize") || !strcmp(name, "hw.physmem"))) {
        spoofMem(oldp, oldlenp);
    }
    return ret;
}
