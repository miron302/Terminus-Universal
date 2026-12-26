# Terminus Porting Guide: iOS 27.0-27.2.1

## Goal
Port Terminus to run on every iPhone device that can run iOS 27.0 through 27.2.1 using the OffsetFinder2 tool from https://github.com/c22dev/OffsetFinder2.

## Current State
- **7 profiles** already exist in Terminus
- **~85+ iPhone device/build combinations** need profiling
- OffsetFinder2 tool is ready at `/tmp/OffsetFinder2/`

## Device/Build Matrix

### iOS 27.0 (build 24A437) - 31 devices
| Device | Notes |
|--------|-------|
| iPhone12,1-5,8 | First-gen iPhone12 series |
| iPhone13,1-4 | iPhone 12/13 series |
| iPhone14,2-8 | iPhone 14 series |
| iPhone15,2-5 | iPhone 15 series |
| iPhone16,1-2 | iPhone 16 series |
| iPhone17,1-5 | iPhone 17 series |
| iPhone18,1-5 | iPhone 18 series |
| iPhone19,3,7 | iPhone 19 series |

### iOS 27.1 (build 24A94425) - 1 device
| Device | Status |
|--------|--------|
| iPhone19,4 | Already profiled (iPhone Duo) |

### iOS 27.2 (build 24B119) - 31 devices
| Device | Notes |
|--------|-------|
| iPhone12,1-5,8 | Includes iPhone12,5 (never profiled) |
| iPhone13,1-4 | iPhone 12/13 series |
| iPhone14,2-8 | iPhone 14 series |
| iPhone15,2-5 | iPhone 15 series |
| iPhone16,1-2 | iPhone 16 series |
| iPhone17,1-5 | iPhone 17 series |
| iPhone18,1-5 | iPhone 18 series |
| iPhone19,3,4,7 | iPhone 19 series |

### iOS 27.2.1 (build 24B156) - 31 devices
| Device | Notes |
|--------|-------|
| iPhone12,1-5,8 | Includes iPhone12,5 (never profiled) |
| iPhone13,1-4 | iPhone 12/13 series |
| iPhone14,2-8 | iPhone 14 series |
| iPhone15,2-5 | iPhone 15 series |
| iPhone16,1-2 | iPhone 16 series |
| iPhone17,1-5 | iPhone 17 series |
| iPhone18,1-5 | iPhone 18 series |
| iPhone19,3,4,7 | iPhone 19 series |

## Subtype Mapping (Critical for Profile Generation)

### H12 (subtype 3) - Used by iPhone12 series
- **Read Sink Planes**: 235/236
- **Write Planes**: 91/92
- **Zero Template**: `zero_h12_template`
- **Read Post Object Link**: 0
- **Examples**: iPhone12,1, iPhone12,8, iPhone13-14 series

### H18 (subtype 11) - Used by iPhone19 series
- **Read Sink Planes**: 237/238
- **Write Planes**: 93/94
- **Zero Template**: `zero_h18_template`
- **Read Post Object Link**: 0x2710
- **Examples**: iPhone19,2, iPhone19,4

### H16 (subtypes 4-6, 9-10) - Used by some iPhone12,5 and iPhone13-18
- **Read Sink Planes**: varies (typically 237/238)
- **Write Planes**: varies (typically 93/94)
- **Zero Template**: subtype-specific (`zero_s4_template` through `zero_s10_template`)
- **Examples**: iPhone12,5, iPhone13-18 series

## OffsetFinder2 Usage

### Prerequisites
```bash
# Install dependencies
pip3 install capstone
brew install blacktop/tap/ipsw

# Clone OffsetFinder2 (already done at /tmp/OffsetFinder2)
git clone https://github.com/c22dev/OffsetFinder2.git /tmp/OffsetFinder2
```

### Generate Profile from IPSW
```bash
cd /tmp/OffsetFinder2
./run.sh <IPSW_URL> --device <identifier> --build <buildid> --version <ver> -o ./offsets/
```

### Generate Profile from Local Kernelcache
```bash
cd /tmp/OffsetFinder2
./run.sh /path/to/kernelcache.release.<build> --device <identifier> --build <buildid> -o ./offsets/
```

### Output Format
The tool generates a `.h` file containing a C struct initializer. Example for iPhone12,1-24B156:

```c
{
    .identifier = "iphone12,1-24B156",
    .machine = "iPhone12,1",
    .build = "24B156",
    .capabilities = KRWCapabilityBootKCRead | KRWCapabilityBootKCWrite | ...,
    .staticKernelBase = 0xfffffff00700c000ULL,
    .imageSize = 0x3fe8000ULL,
    .traceRingBase = 0xfffffff00afb3190ULL,
    .traceRingCounter = 0xfffffff00afcb190ULL,
    .scratchBase = 0xfffffff00ad9d000ULL,
    .scratchSize = 0x3000ULL,
    .textExecBase = 0xfffffff00a1a4000ULL,
    .textExecProbeSize = 0x100000ULL,
    .hostVMInfo64ControlBase = 0xfffffff00acd00f0ULL,
    .hostVMInfo64DataBase = 0xfffffff00ad5d650ULL,
    .hostVMInfo64Size = 0x1a0,
    .bulkReadControlBase = 0xfffffff00acd01e0ULL,
    .bulkReadDataBase = 0xfffffff00ad5d8ecULL,
    .bulkReadFlavor = 3,
    .bulkReadCount = 4,
    .bulkReadAckControlBase = 0xfffffff00acd0118ULL,
    .bulkReadAckDataBase = 0xfffffff00ad5d7f0ULL,
    .bulkReadAckFlavor = 5,
    .bulkReadAckCount = 12,
    .readPostObjectLinkOffset = 0,
    .readSinkLowPlane = 235,
    .readSinkHighPlane = 236,
    .hwxCPUSubtype = 3,
    .readTemplate = "read_h12_template",
    .readTemplateSize = 65536,
    .readTemplateSHA256 = "d877368e572f5f2fb95f4a4597ad199b2cae84e4f7d574418e3272fc045bd20b",
    .writeTemplate = "write_max_template",
    .writeTemplateSize = 81920,
    .writeTemplateSHA256 = "e42142a4703dc6f575eda8ce3b3044a77a4b35b51b22a731455c3585d188e280",
    .writeLowPlane = 91,
    .writeHighPlane = 92,
    .exactBindVectorOffset = 0x160,
    .exactWriteTemplate = "write_exact6_template",
    .exactWriteTemplateSize = 81920,
    .exactWriteTemplateSHA256 = "8c176a4379c7c7ad30558ba5452c3f1f573f7b3bb430ddff48ae14a08cc8b636",
    .zeroTemplate = "zero_h12_template",
    .zeroTemplateSize = 65536,
    .zeroTemplateSHA256 = "f2bd0dbb4838a10763c8ba381cbedc551528b7c7dc40f285e0e1fd6e2fad16dc",
    .zeroMapCount = 1,
},
```

## Porting Workflow

### Step 1: Obtain IPSW Files
Download IPSW firmware files for each device/build from Apple's firmware CDN:
- Format: `https://updates.cdn-apple.com/2026FallFCS/<path>/<device>_<version>_<build>_Restore.ipsw`
- Alternative: Use local kernelcache files from device backups

### Step 2: Run OffsetFinder2
For each device/build combination:
```bash
cd /tmp/OffsetFinder2
./run.sh <IPSW_OR_KERNELCACHE> --device <identifier> --build <buildid> --version <ver> -o ./offsets/
```

### Step 3: Integrate Profile
1. Copy the generated `offsets/<device> <ver> <build>.h` content
2. Paste into `kProfiles[]` in `sources/krw/target_profile.m`
3. Ensure the entry matches the format of existing profiles

### Step 4: Rebuild and Test
1. Rebuild Terminus
2. Test on device with iOS 27.0-27.2.1
3. Verify `krw_init` succeeds
4. Test kernel reads and writes
5. Test `krw_deinit` restore

### Step 5: Validate
- Test with multiple read/write operations
- Verify deinit restores original state
- Test edge cases (unaligned addresses, cross-page IO, etc.)

## Automation Script
I've created `/Users/miron/Projects/Terminus/port_terminus_ios27.sh` that:
1. Iterates through all 85+ device/build combinations
2. Attempts to run OffsetFinder2 with IPSW URLs or local kernelcache
3. Handles failures gracefully
4. Outputs generated profiles to `./offsets_ios27/`

Run it with:
```bash
cd /Users/miron/Projects/Terminus
./port_terminus_ios27.sh
```

## Priority Order for Profiling

### Phase 1: High Priority (iPhone12,5 on all iOS versions + iPhone13-18 series)
These devices have never been profiled and are highest priority.

### Phase 2: Medium Priority (iPhone19,3,7 on all iOS versions)
4 devices across 4 iOS versions.

### Phase 3: Lower Priority (verify existing profiles work on new builds)
Check if existing profiles need updates for new iOS point releases.

## Known Challenges

1. **IPSW Access**: Apple CDN returns 403 without authentication
   - Solution: Use local kernelcache files or obtain valid URLs
   
2. **ANE Subtype Variation**: Different devices use different HWX subtypes
   - Solution: OffsetFinder2 output tells you the subtype; use correct template
   
3. **Plane Geometry**: Read/write/sink planes vary per device
   - Solution: Always use OffsetFinder2 output, don't hardcode
   
4. **Compiler Cloning**: Some devices need compiler-clone transport
   - Solution: OffsetFinder2 will warn if needed; pass `--no-bulk` if needed

5. **Hardware Validation**: Generated carriers must be tested on actual devices
   - Solution: Test each profile on target hardware

## Reference Files Created

| File | Purpose |
|------|---------|
| `ios27_devices_analysis.md` | Complete device/iOS version mapping |
| `PORTING_PLAN.md` | Detailed porting roadmap |
| `SUMMARY.md` | This summary |
| `port_terminus_ios27.sh` | Automation script |
| `PORTING_GUIDE.md` | This guide |

## Next Steps

1. **Obtain IPSW files** for target devices (from Apple CDN or backups)
2. **Run the porting script**: `./port_terminus_ios27.sh`
3. **Review generated profiles** in `./offsets_ios27/`
4. **Paste profiles** into `sources/krw/target_profile.m`
5. **Rebuild Terminus** and test on hardware
6. **Validate** read/write operations and deinit

## Example Commands

```bash
# Run offset finder for iPhone12,5 on iOS 27.2.1
cd /tmp/OffsetFinder2
./run.sh https://updates.cdn-apple.com/.../iPhone12,5_27.2.1_24B156_Restore.ipsw \
    --device iPhone12,5 --build 24B156 --version 27.2.1 -o ./offsets/

# Or with local kernelcache
./run.sh /path/to/kernelcache.release.24B156 --device iPhone12,5 --build 24B156 -o ./offsets/

# Result: offsets/iPhone12,5 27.2.1 24B156.h
# Paste content into sources/krw/target_profile.m
```

## Template Files (already in Terminus resources)
- `read_h12_template.hwx` - H12 read carrier
- `read_template.hwx` - H16/H18 read carrier
- `write_max_template.hwx` - Max write carrier
- `write_exact6_template.hwx` - Exact write carrier
- `zero_h12_template.hwx` - H12 zero carrier
- `zero_h18_template.hwx` - H18 zero carrier
- `zero_template.hwx` - Generic zero carrier

These are used by OffsetFinder2 and need to remain in `terminus/resources/`.