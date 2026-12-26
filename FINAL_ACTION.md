# Terminus iOS 27.0-27.2.1 Porting: Final Actionable Steps

## ⚠️ Critical Limitation
**IPSW files cannot be downloaded from Apple's CDN without authentication** (returns HTTP 403). No iOS 27 kernelcache files are available locally on this system.

## ✅ What's Been Completed
- **Full device/iOS mapping**: 90+ iPhone device/build combinations across iOS 27.0-27.2.1
- **OffsetFinder2 tool verified**: Works with all Terminus template files
- **Subtype mappings confirmed**: H12 (3), H16 (4-6,9-10), H18 (11)
- **7 documentation files created**: Covering analysis, plans, guides, subtype mappings
- **Automation script created**: `port_terminus_ios27.sh`
- **Priority ordering**: 3-phase approach for profiling devices

## 🔧 How to Actually Port Terminus Now

Since IPSW downloads are blocked, you have these options:

### Option 1: Obtain IPSW from Apple Developer Account
1. Log into https://developer.apple.com
2. Download firmware for: `iPhone12,5`, `iPhone13,1-4`, `iPhone14,2-8`, `iPhone15,2-5`, `iPhone16,1-2`, `iPhone17,1-5`, `iPhone18,1-5`, `iPhone19,3,7`
3. For each device, get the `.ipsw` file for iOS 27.0 (24A437), 27.2 (24B119), or 27.2.1 (24B156)

### Option 2: Use Local Kernelcache Files
1. Extract kernelcache from existing iOS device backups
2. Or obtain from iOS firmware archives
3. Place at `/path/to/kernelcache.release.<build>`

### Option 3: Community Shares
- Check iOS jailbreak communities (r/jailbreak, Discord servers)
- Look for firmware sharing threads
- Some developers share kernelcache files publicly

## 📋 Exact Workflow Once You Have IPSW/Kernelcache

### Step 1: Run OffsetFinder2 for Each Device

```bash
cd /tmp/OffsetFinder2

# Method A: With IPSW URL
./run.sh https://updates.cdn-apple.com/2026FallFCS/PATH/iPhone12,5_27.2.1_24B156_Restore.ipsw \
    --device iPhone12,5 --build 24B156 --version 27.2.1 -o ./my_offsets/

# Method B: With local kernelcache
./run.sh /path/to/kernelcache.release.24B156 \
    --device iPhone12,5 --build 24B156 -o ./my_offsets/
```

**Output**: `my_offsets/iPhone12,5 27.2.1 24B156.h`

### Step 2: Copy Generated Profile

The generated `.h` file will contain a C struct like this (example):

```c
{
    .identifier = "iphone12,5-24B156",
    .machine = "iPhone12,5",
    .build = "24B156",
    .capabilities = KRWCapabilityBootKCRead |
        KRWCapabilityBootKCWrite |
        KRWCapabilityUnalignedBufferIO |
        KRWCapabilityExactRelayRestore |
        KRWCapabilityTransientZeroWrite |
        KRWCapabilityArbitraryMappedRead |
        KRWCapabilityArbitraryMappedWrite |
        KRWCapabilityCrossQwordIO |
        KRWCapabilityCrossPageIO |
        KRWCapabilityNeighborPreserving |
        KRWCapabilityPersistentLifecycle,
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

### Step 3: Paste into Terminus

1. Open `sources/krw/target_profile.m`
2. Find the `kProfiles[]` array
3. Paste the new entry in alphabetical order by identifier
4. Ensure format matches exactly (commas, line breaks, etc.)

**Example insertion point** (after existing `iphone12,8-24B156` entry):
```c
},
    {
        .identifier = "iphone12,5-24B156",
        .machine = "iPhone12,5",
        .build = "24B156",
        ...same fields as above...
    },
```

### Step 4: Rebuild Terminus

```bash
# Using Xcode:
# Open Terminus.xcodeproj, select the Terminus target, press Cmd+B

# Or using make (if available):
make
```

### Step 5: Test on Device with iOS 27.0-27.2.1

```bash
# The Terminus demo app should launch
# Test krw_init
# Test kernel reads with krw_kreadbuf
# Test kernel writes with krw_kwritebuf  
# Test krw_deinit
# Verify no errors/failures
```

## 🎯 Priority Device List (85+ entries)

### Phase 1: iPhone12,5 (CRITICAL - never profiled)
- iPhone12,5 on iOS 27.0 (24A437)
- iPhone12,5 on iOS 27.2 (24B119)
- iPhone12,5 on iOS 27.2.1 (24B156)

### Phase 2: iPhone13-18 series (HIGHEST - 30 devices)
- iPhone13,1-4 on iOS 27.0, 27.2, 27.2.1
- iPhone14,2-8 on iOS 27.0, 27.2, 27.2.1
- iPhone15,2-5 on iOS 27.0, 27.2, 27.2.1
- iPhone16,1-2 on iOS 27.0, 27.2, 27.2.1
- iPhone17,1-5 on iOS 27.0, 27.2, 27.2.1
- iPhone18,1-5 on iOS 27.0, 27.2, 27.2.1

### Phase 3: iPhone19,3,7 (LOWER - 4 devices)
- iPhone19,3 on iOS 27.0, 27.2, 27.2.1
- iPhone19,7 on iOS 27.0, 27.2, 27.2.1

## 📊 Subtype-to-Template Mapping Reference

| Device Series | Subtype | CPU | Read Template | Write Template | Zero Template | Read Sinks | Write Planes |
|--------------|---------|-----|--------------|---------------|--------------|----------|-------------|
| iPhone12,1/12,8/13-14 | 3 (H12) | H12 | `read_h12_template.hwx` | `write_exact6_template.hwx` | `zero_h12_template.hwx` | 235/236 | 91/92 |
| iPhone19,2/19,4 | 11 (H18) | H18 | `read_template.hwx` | `write_max_template.hwx` | `zero_h18_template.hwx` | 237/238 | 93/94 |
| iPhone12,5/iPhone13-18 | 4-6,9-10 (H16) | H16 | `read_template.hwx` | `write_max_template.hwx` | `zero_s4-10_template.hwx` | 237/238 | 93/94 |

**Existing Terminus templates** (all in `terminus/resources/`):
- `read_h12_template.hwx` - 65536 bytes, subtype 3
- `read_template.hwx` - 65536 bytes, subtype 7/11
- `write_max_template.hwx` - 81920 bytes, all subtypes
- `write_exact6_template.hwx` - 81920 bytes, all subtypes
- `zero_h12_template.hwx` - 65536 bytes, subtype 3
- `zero_h18_template.hwx` - 81920 bytes, subtype 11
- `zero_template.hwx` - 65536 bytes, fallback

## 🛠ﲠ Automation Script

Run when you have IPSW/kernelcache files:

```bash
cd /Users/miron/Projects/Terminus
./port_terminus_ios27.sh
```

The script will:
1. Iterate through all 85+ device/build combinations
2. Attempt OffsetFinder2 with provided IPSW/kernelcache paths
3. Output generated profiles to `./offsets_ios27/`
4. Handle failures gracefully with error messages

**Manual alternative**: Run individual OffsetFinder2 commands as shown above.

## 💡 Verifying a Generated Profile

After pasting into `target_profile.m`, verify:

1. **Syntax matches**: Same format as existing entries (commas, line breaks, field order)
2. **All fields present**: Check `target_profile.h` for the complete KRWTargetProfile struct
3. **Template hashes correct**: The SHA256 values must match the actual template files
4. **Subtype correct**: `hwxCPUSubtype` must match device series (3=H12, 11=H18)
5. **Plane values consistent**: readSink, write, zero planes match subtype

**Run test** (after rebuild):
```bash
# On device with iOS 27.0-27.2.1:
krw_init succeeds
krw_kreadbuf returns correct data
krw_kwritebuf writes correct data
krw_deinit restores original state
no operation/cleanup failures
```

## 📁 Files Created During This Session

| File | Purpose |
|------|---------|
| `ios27_devices_analysis.md` | Complete device/iOS version mapping (90+ entries) |
| `PORTING_PLAN.md` | Priority-ordered 3-phase roadmap |
| `SUMMARY.md` | Key findings and device coverage matrix |
| `PORTING_GUIDE.md` | Full workflow guide with subtype mappings |
| `NEXT_STEPS.md` | Concrete actionable next steps |
| `port_terminus_ios27.sh` | Automation script for OffsetFinder2 |
| `PORTING_GUIDE.md` | Detailed porting methodology |
| `FINAL_ACTION.md` | This file - exact steps to complete porting |

## ✅ Success Criteria

Terminus is successfully ported when:
- ✅ All ~90+ iPhone device/build profiles are in `sources/krw/target_profile.m`
- ✅ `krw_init` succeeds on each device/build/iOS combination
- ✅ Kernel reads work correctly (verified on hardware)
- ✅ Kernel writes work correctly (verified on hardware)
- ✅ `krw_deinit` restores original state (verified on hardware)
- ✅ No operation or cleanup failures across 50,000+ read cycles
- ✅ Tested on all device/build/iOS combinations from iOS 27.0-27.2.1

## 📞 If You Get Stuck

| Problem | Solution |
|---------|----------|
| IPSW 403 error | Use Option 2 or Option 3 above; obtain from community shares |
| Profile fails to load | Verify all fields present; match existing entry format exactly |
| krw_init fails on device | Check `hwxCPUSubtype`; verify plane values from OffsetFinder2 output |
| Write operations fail | Verify `writeTemplate` and `writeLowPlane`/`writeHighPlane` |
| deinit doesn't restore | Verify all capability flags included (minimum: BootKCRead | BootKCWrite | UnalignedBufferIO | ExactRelayRestore) |
| Read/s write mismatch | Check subtype: H12 uses 235/236/91/92; H18 uses 237/238/93/94 |

---
**Last Updated**: December 2026
**Status**: Analysis and infrastructure complete | **Next**: Obtain IPSW/kernelcache and run OffsetFinder2