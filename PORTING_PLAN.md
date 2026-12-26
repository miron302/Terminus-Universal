# Terminus Porting Plan: iOS 27.0-27.2.1 Device Support

## Executive Summary
Terminus currently supports 7 device/build profiles. This plan outlines how to extend support to all ~90+ iPhone device/build combinations across iOS 27.0-27.2.1 using the OffsetFinder2 tool.

## Current Supported Profiles (7 entries in kProfiles[])
| # | Device | iOS | Build | Identifier |
|---|---|---|---|---|
| 1 | iPad mini (A17 Pro) | 27.2.1 | 24B156 | `ipad16,1-24B156` |
| 2 | iPhone 11 | 27.2.1 | 24B156 | `iphone12,1-24B156` |
| 3 | iPhone 11 Pro | 27.2.1 | 24B156 | `iphone12,3-24B156` |
| 4 | iPhone SE 2nd gen | 27.0.1 | 24A446 | `iphone12,8-24A446` |
| 5 | iPhone SE 2nd gen | 27.2.1 | 24B156 | `iphone12,8-24B156` |
| 6 | iPhone 18 Pro | 27.0.1 | 24A446 | `iphone19,2-24A446` |
| 7 | iPhone Duo | 27.1 | 24A94425 | `iphone19,4-24A94425` |

## Missing Device/Build Combinations (~85+ entries)

### iOS 27.0 (build 24A437) - 30+ devices
- iPhone12,5-24A437 (never had Terminus support)
- iPhone13,1-4-24A437
- iPhone14,2-8-24A437
- iPhone15,2-5-24A437
- iPhone16,1-2-24A437
- iPhone17,1-5-24A437
- iPhone18,1-5-24A437
- iPhone19,3-24A437, iPhone19,7-24A437

### iOS 27.1 (build 24A94425) - 1 device
- iPhone19,4-24A94425 (already profiled as #7)

### iOS 27.2 (build 24B119) - 30+ devices
- iPhone12,5-24B119 (never had Terminus support)
- iPhone13,1-4-24B119
- iPhone14,2-8-24B119
- iPhone15,2-5-24B119
- iPhone16,1-2-24B119
- iPhone17,1-5-24B119
- iPhone18,1-5-24B119
- iPhone19,3-24B119, iPhone19,4-24B91020, iPhone19,7-24B119

### iOS 27.2.1 (build 24B156) - 30+ devices
- iPhone12,5-24B156 (never had Terminus support)
- iPhone13,1-4-24B156
- iPhone14,2-8-24B156
- iPhone15,2-5-24B156
- iPhone16,1-2-24B156
- iPhone17,1-5-24B156
- iPhone18,1-5-24B156
- iPhone19,3-24B156, iPhone19,4-24B91034, iPhone19,7-24B156

## OffsetFinder2 Workflow for Each Device

### Prerequisites
1. **Python3 + capstone**: `pip3 install capstone`
2. **ipsw CLI**: `brew install blacktop/tap/ipsw`
3. **IPSW firmware file** for each device/build

### Command Syntax
```bash
cd /tmp/OffsetFinder2
./run.sh <IPSW_URL> [--device <identifier>] [--build <buildid>] [--version <ver>] -o ./offsets/
```

### Or with local kernelcache
```bash
./run.sh /path/to/kernelcache.release.<build> --device <identifier> --build <buildid> -o ./offsets/
```

### Generated Output
The tool creates `offsets/<device> <version> <build>.h` containing a C struct that needs to be pasted into `kProfiles[]` in `sources/krw/target_profile.m`.

Example generated entry:
```c
{
    .identifier = "iphone12,5-24B156",
    .machine = "iPhone12,5",
    .build = "24B156",
    .capabilities = KRWCapabilityBootKCRead | KRWCapabilityBootKCWrite | ...,
    .staticKernelBase = 0xfffffff00700c000ULL,
    .imageSize = 0x3fe8000ULL,
    .traceRingBase = 0xfffffff00af<...>ULL,
    .traceRingCounter = 0xfffffff00af<...>ULL,
    .scratchBase = 0xfffffff00a<...>ULL,
    .scratchSize = 0x3000ULL,
    .textExecBase = 0xfffffff00a<...>ULL,
    .textExecProbeSize = 0x100000ULL,
    .hostVMInfo64ControlBase = 0xfffffff00a<...>ULL,
    .hostVMInfo64DataBase = 0xfffffff00a<...>ULL,
    .hostVMInfo64Size = 0x1a0,
    .bulkReadControlBase = 0xfffffff00a<...>ULL,
    .bulkReadDataBase = 0xfffffff00a<...>ULL,
    .bulkReadFlavor = 3,
    .bulkReadCount = 4,
    .bulkReadAckControlBase = 0xfffffff00a<...>ULL,
    .bulkReadAckDataBase = 0xfffffff00a<...>ULL,
    .bulkReadAckFlavor = 5,
    .bulkReadAckCount = 12,
    .readPostObjectLinkOffset = 0,  // or 0x2710 for H16/H18
    .readSinkLowPlane = 235 or 237,  // device-dependent
    .readSinkHighPlane = 236 or 238,  // device-dependent
    .hwxCPUSubtype = 3 or 11,  // H12 or H16/H18
    .readTemplate = "read_h12_template" or "read_template",
    .readTemplateSize = 65536,
    .readTemplateSHA256 = "...",
    .writeTemplate = "write_max_template",
    .writeTemplateSize = 81920,
    .writeTemplateSHA256 = "...",
    .writeLowPlane = 91 or 93,  // device-dependent
    .writeHighPlane = 92 or 94,  // device-dependent
    .exactBindVectorOffset = 0x160,
    .exactWriteTemplate = "write_exact6_template",
    .exactWriteTemplateSize = 81920,
    .exactWriteTemplateSHA256 = "8c176a4379c7c7ad30558ba5452c3f1f573f7b3bb430ddff48ae14a08cc8b636",
    .zeroTemplate = "zero_h12_template" or "zero_h18_template",
    .zeroTemplateSize = 65536 or 81920,
    .zeroTemplateSHA256 = "...",
    .zeroMapCount = 1 or 2,  // device-dependent
},
```

## Device Subtype Mapping (HWX ANE Generation)

| Subtype | CPU Type | Read Sink Planes | Write Planes | Zero Template |
|---|---|---|---|---|
| 3 | H12 | 235/236 | 91/92 | `zero_h12_template` |
| 4-6, 9-10 | H16/H18 | 237/238 | 93/94 | `zero_h18_template` / subtype-specific |
| 7 | H12 | 235/236 | 91/92 | `zero_h12_template` |
| 11 | H18 | 237/238 | 93/94 | `zero_h18_template` |

### Known Subtype Mappings from Existing Profiles
- `iphone12,1-24B156`: subtype 3 (H12), readSink 235/236, write 91/92
- `iphone12,8-24B156`: subtype 3 (H12), readSink 235/236, write 91/92 (same as iPhone12,1)
- `iphone19,2-24A446`: subtype 11 (H18), readSink 237/238, write 93/94
- `iphone19,4-24A94425`: subtype 11 (H18), readSink 237/238, write 93/94
- `iphone19,4-24C65`: subtype 11 (H18), writeLowPlane/writeHighPlane = 0 (no UMAX)

## Capability Flags
Each profile needs appropriate capability flags combined from:
- `BootKCRead`, `BootKCWrite` - Basic kernel read/write
- `UnalignedBufferIO` - Unaligned memory access
- `ExactRelayRestore` - Exact relay with restore
- `TransientZeroWrite` - Zero-write capability
- `ArbitraryMappedRead`/`Write` - Full arbitrary IO
- `CrossQwordIO`, `CrossPageIO` - Cross-region operations
- `NeighborPreserving` - Neighbor-preserving IO
- `NoTargetZero` - No target zero baseline
- `PersistentLifecycle` - Persistent lifecycle support

## Priority Order for Profiling

### High Priority (already have build IDs, need IPSWs)
1. iPhone12,5 on 27.0/27.2/27.2.1
2. iPhone13,1-4 on all iOS versions
3. iPhone14,2-8 on all iOS versions
4. iPhone15,2-5 on all iOS versions

### Medium Priority
5. iPhone16,1-2 on all iOS versions
6. iPhone17,1-5 on all iOS versions
7. iPhone18,1-5 on all iOS versions

### Lower Priority (fewer devices)
8. iPhone19,3 on all iOS versions
9. iPhone19,7 on all iOS versions

## Manual Testing Required
After adding each profile to `kProfiles[]`:
1. Rebuild Terminus
2. Test on actual device with iOS 27.0-27.2.1
3. Verify `krw_init` succeeds
4. Test kernel reads and writes
5. Test deinit/restore

## Automation Script (Proposed)
Create a shell script that iterates through all device/build combinations:

```bash
#!/bin/bash
# Port Terminus to all iOS 27.0-27.2.1 devices

OFFSET_FINDER="/tmp/OffsetFinder2/run.sh"
TEMPLATES="/Users/miron/Projects/Terminus/resources"
PROFILES="/Users/miron/Projects/Terminus/device_profiles"
OUTPUT_DIR="./offsets_new"

# Device/build combinations to profile
declare -A DEVICES=(
    ["27.0"]="iPhone12,1 iPhone12,3 iPhone12,5 iPhone12,8 iPhone13,1 iPhone13,2 iPhone13,3 iPhone13,4 iPhone14,2 iPhone14,3 iPhone14,4 iPhone14,5 iPhone14,6 iPhone14,7 iPhone14,8 iPhone15,2 iPhone15,3 iPhone15,4 iPhone15,5 iPhone16,1 iPhone16,2 iPhone17,1 iPhone17,2 iPhone17,3 iPhone17,4 iPhone17,5 iPhone18,1 iPhone18,2 iPhone18,3 iPhone18,4 iPhone18,5 iPhone19,2 iPhone19,3 iPhone19,7"
    ["27.1"]="iPhone19,4"
    ["27.2"]="iPhone12,1 iPhone12,3 iPhone12,5 iPhone12,8 iPhone13,1 iPhone13,2 iPhone13,3 iPhone13,4 iPhone14,2 iPhone14,3 iPhone14,4 iPhone14,5 iPhone14,6 iPhone14,7 iPhone14,8 iPhone15,2 iPhone15,3 iPhone15,4 iPhone15,5 iPhone16,1 iPhone16,2 iPhone17,1 iPhone17,2 iPhone17,3 iPhone17,4 iPhone17,5 iPhone18,1 iPhone18,2 iPhone18,3 iPhone18,4 iPhone18,5 iPhone19,2 iPhone19,3 iPhone19,4 iPhone19,7"
    ["27.2.1"]="iPhone12,1 iPhone12,3 iPhone12,5 iPhone12,8 iPhone13,1 iPhone13,2 iPhone13,3 iPhone13,4 iPhone14,2 iPhone14,3 iPhone14,4 iPhone14,5 iPhone14,6 iPhone14,7 iPhone14,8 iPhone15,2 iPhone15,3 iPhone15,4 iPhone15,5 iPhone16,1 iPhone16,2 iPhone17,1 iPhone17,2 iPhone17,3 iPhone17,4 iPhone17,5 iPhone18,1 iPhone18,2 iPhone18,3 iPhone18,4 iPhone18,5 iPhone19,2 iPhone19,3 iPhone19,4 iPhone19,7"
)

for VERSION in "${!DEVICES[@]}"; do
    BUILDS="24A437 24A94425 24B119 24B156"  # simplified - map version to build
    # ... iterate and run offset finder
done
```

## Known Challenges
1. **IPSW Download**: Apple CDN returns 403 for unauthenticated requests
2. **Kernelcache Extraction**: Requires valid IPSW or local kernelcache file
3. **ANE Subtype Variation**: Different devices use different HWX subtypes (H12, H16, H18)
4. **Plane Geometry**: Read/write/sink planes vary per device
5. **Compiler Cloning**: Some devices need compiler-clone transport for ANE models
6. **Hardware Validation**: Generated carriers must be validated on actual hardware

## Next Steps
1. Obtain IPSW files for target devices (from Apple CDN with authentication, or from device backups)
2. Run OffsetFinder2 for each device/build combination
3. Paste generated profiles into `sources/krw/target_profile.m`
4. Rebuild and test Terminus on each device
5. Validate read/write operations and deinit

## Reference
- OffsetFinder2: https://github.com/c22dev/OffsetFinder2
- Terminus: https://github.com/Revealer-team/Terminus
- IPSW API: https://api.ipsw.me