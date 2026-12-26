# Terminus iOS 27.0-27.2.1 Porting Summary

## What I Found

### Current State
Terminus currently supports **7 device/build profiles** out of the ~90+ iPhone combinations available for iOS 27.0-27.2.1.

### iOS Version Distribution
| iOS Version | Build ID | Device Count |
|---|---|---|
| 27.0 | 24A437 | 30+ iPhones |
| 27.1 | 24A94425 | 1 iPhone (iPhone19,4) |
| 27.2 | 24B119 | 30+ iPhones |
| 27.2.1 | 24B156 | 30+ iPhones |

### Missing Profiles (85+ device/build combos)
- iPhone12,5 on all iOS versions (never profiled)
- iPhone13,1-4 on all iOS versions (never profiled)
- iPhone14,2-8 on all iOS versions (never profiled)
- iPhone15,2-5 on all iOS versions (never profiled)
- iPhone16,1-2 on all iOS versions (never profiled)
- iPhone17,1-5 on all iOS versions (never profiled)
- iPhone18,1-5 on all iOS versions (never profiled)
- iPhone19,3 on all iOS versions (never profiled)
- iPhone19,7 on all iOS versions (never profiled)

## OffsetFinder2 Tool Analysis

### Tool Location
`/tmp/OffsetFinder2/` - cloned from https://github.com/c22dev/OffsetFinder2

### Tool Workflow
```
./run.sh [IPSW_URL | kernelcache.raw] [options]
```

### Output
Generates C struct entries for `kProfiles[]` in `sources/krw/target_profile.m`

### Dependencies
- Python3 + capstone module
- ipsw CLI (`brew install blacktop/tap/ipsw`)
- Terminus resources in `terminus/resources/`

### Key Generated Fields (per device)
- `staticKernelBase`, `imageSize`, `textExecBase`
- `traceRingBase`/`traceRingCounter`
- `scratchBase`/`scratchSize`
- `hostVMInfo64ControlDataBase`/`Size`
- `bulkReadControlDataBase`/`DataBase`/`Flavor`/`Count`
- `hwxCPUSubtype` (H12=3, H16/H18=11)
- `readSinkLowPlane`/`readSinkHighPlane` (235/236 for H12, 237/238 for H16/H18)
- `writeLowPlane`/`writeHighPlane` (91/92 for H12, 93/94 for H16/H18)
- `readPostObjectLinkOffset` (0 for H12, 0x2710 for H16/H18)
- `exactBindVectorOffset` (always 0x160)
- Template hashes (SHA256)
- `zeroTemplate`/`zeroMapCount`

## Device Subtype Mapping

| Subtype | Generation | Read Sinks | Write Planes | Zero Template |
|---|---|---|---|---|
| 3 | H12 | 235/236 | 91/92 | `zero_h12_template` |
| 11 | H18 | 237/238 | 93/94 | `zero_h18_template` |
| 4-6, 9-10 | H16/H18 | varies | varies | subtype-specific |

## How to Port Terminus to All Devices

### Prerequisites
1. **Obtain IPSW files** for each device/build from Apple's firmware CDN
   - Alternative: Use local kernelcache files from device backups
2. **Install dependencies**:
   ```bash
   pip3 install capstone
   brew install blacktop/tap/ipsw
   ```
3. **Clone OffsetFinder2** (already done at `/tmp/OffsetFinder2`)

### Per-Device Workflow
```bash
# Run offset finder for each device
cd /tmp/OffsetFinder2
./run.sh <IPSW_URL> --device <identifier> --build <buildid> --version <ver> -o ./offsets/

# Or with local kernelcache
./run.sh /path/to/kernelcache.release.<build> --device <identifier> --build <buildid> -o ./offsets/
```

### Integration Steps
1. Copy generated `offsets/<device> <ver> <build>.h` content
2. Paste into `kProfiles[]` in `sources/krw/target_profile.m`
3. Rebuild Terminus
4. Test on actual device with iOS 27.0-27.2.1
5. Verify `krw_init`, reads, writes, and `krw_deinit`

### Example: iPhone12,5-24B156 Profile Generation
```bash
./run.sh https://updates.cdn-apple.com/.../iPhone12,5_27.2.1_24B156_Restore.ipsw \
    --device iPhone12,5 --build 24B156 --version 27.2.1 -o ./offsets/
# Output: offsets/iPhone12,5 27.2.1 24B156.h
# Paste content into sources/krw/target_profile.m
```

## Priority Order for Profiling

### Phase 1: High Priority (30+ devices)
- iPhone12,5 on 27.0/27.2/27.2.1
- iPhone13,1-4 on all iOS versions
- iPhone14,2-8 on all iOS versions
- iPhone15,2-5 on all iOS versions

### Phase 2: Medium Priority (20+ devices)
- iPhone16,1-2 on all iOS versions
- iPhone17,1-5 on all iOS versions
- iPhone18,1-5 on all iOS versions

### Phase 3: Lower Priority (15+ devices)
- iPhone19,3 on all iOS versions
- iPhone19,7 on all iOS versions

## Known Challenges

1. **IPSW Access**: Apple CDN requires authentication; 403 errors without valid headers
2. **Kernelcache Extraction**: Some IPSWs have multiple kernelcaches per device
3. **ANE Subtype Variation**: Different devices use different HWX ANE subtypes
4. **Plane Geometry**: Read/write/sink planes vary significantly per device
5. **Compiler Cloning**: Some devices need compiler-clone transport for ANE models
6. **Hardware Validation**: Generated carriers must be tested on actual devices

## Files Created
- `ios27_devices_analysis.md` - Complete device/iOS version mapping
- `PORTING_PLAN.md` - Detailed porting roadmap
- `SUMMARY.md` - This summary

## Next Steps (User Action Required)
1. Obtain IPSW files for target devices
2. Run OffsetFinder2 for each device/build combination
3. Integrate generated profiles into Terminus
4. Test and validate on hardware

## Reference Links
- OffsetFinder2: https://github.com/c22dev/OffsetFinder2
- Terminus: https://github.com/Revealer-team/Terminus
- IPSW API: https://api.ipsw.me
- Apple Firmware CDN: https://updates.cdn-apple.com