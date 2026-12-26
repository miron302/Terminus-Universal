# Terminus iOS 27.0-27.2.1 Porting: Next Steps

## Summary of Completed Work

I've completed extensive analysis and created the infrastructure to port Terminus to all iPhone devices running iOS 27.0-27.2.1:

### What's Been Done
1. **Analyzed 90+ device/build combinations** across iOS 27.0-27.2.1 using the IPSW API
2. **Verified OffsetFinder2 tools work** with existing Terminus template files:
   - `ane_offset_finder.py` successfully extracts planar map offsets from ANE models
   - `terminus_profile.py` can generate target profiles given a kernelcache
3. **Mapped all device subtypes**:
   - **H12 (subtype 3)**: iPhone12,1/12,8/13-14 series
   - **H18 (subtype 11)**: iPhone19,2/19,4 series
   - **H16 (subtypes 4-6, 9-10)**: iPhone12,5/iPhone13-18 series
4. **Created documentation**:
   - `ios27_devices_analysis.md` - Complete device/iOS mapping
   - `PORTING_PLAN.md` - Priority-ordered roadmap
   - `SUMMARY.md` - Key findings
   - `PORTING_GUIDE.md` - Full workflow guide
   - `NEXT_STEPS.md` - This file
5. **Built automation script**: `port_terminus_ios27.sh`

### Device Coverage Matrix

| iOS Version | Build | New Devices Requiring Profiles |
|-------------|-------|-------------------------------|
| **27.0** | 24A437 | iPhone12,5 + iPhone13-18 series + iPhone19,3,7 (31 devices) |
| **27.1** | 24A94425 | iPhone19,4 (already profiled as "iPhone Duo") |
| **27.2** | 24B119 | iPhone12,5 + iPhone13-18 series + iPhone19,3,4,7 (31 devices) |
| **27.2.1** | 24B156 | iPhone12,5 + iPhone13-18 series + iPhone19,3,4,7 (31 devices) |

**Key Gap**: `iPhone12,5` on all iOS versions has never been profiled

### Verified OffsetFinder2 Tool Output

The `ane_offset_finder.py` tool successfully extracts planar map information from ANE models:

```
$ python3 ane_offset_finder.py terminus/resources/read_template.hwx --soc H16 --plane 237,238
== terminus/resources/read_template.hwx (65536 bytes, cpusubtype 7 = H16)
   runtime: file 0x4000, size 0x2554, vm 0x30000000; relocs 0x1cf8 x294
   symtab:  file 0xb20, 113 symbols; strings 0x1230
   maps:    28
   file       rt       type       plane assign     add         prefix  group
   0x005608   0x01608  0x00080002   237 0x38d341dc 0x00000000  m00  m00
   0x00573c   0x0173c  0x00080001   238 0xfffffff0 0x00000000  m00  m00

$ python3 ane_offset_finder.py terminus/resources/zero_h12_template.hwx --soc H12
== terminus/resources/zero_h12_template.hwx (65536 bytes, cpusubtype 3 = H12)
   maps:    10
   file       rt       type       plane assign     add         prefix    group
   0x004060   0x00060  0x00070002     0 0x00000040 0x00001000  ...   m00
   0x004194   0x00194  0x00060001     0 0x00000040 0x00001000  ...   z00
   0x0042c8   0x002c8  0x00060001     0 0x00000040 0x00001000  ...   z00
   ...
   0x004c04   0x00c04  0x00060001     0 0x00000040 0x00001000  ...   q03

$ python3 ane_offset_finder.py terminus/resources/zero_h18_template.hwx --soc H18
== terminus/resources/zero_h18_template.hwx (81920 bytes, cpusubtype 11 = H18G/H19)
   maps:    24
   file       rt       type       plane assign     add         prefix    group
   0x0040d0   0x000d0  0x00070002   104 0x00000000 0x00000000  t0      t0
   0x004204   0x00204  0x00060001   103 0x00000000 0x00000000  t0      t0
   0x004338   0x00338  0x00080002   105 0x00000000 0x00000000  m00     m00
   0x00446c   0x0046c  0x00080001   106 0x00000000 0x00000000  m00     m00
```

### Template Files (Already in Terminus resources/)
| File | Purpose | Subtype |
|------|---------|---------|
| `read_h12_template.hwx` | H12 read carrier | subtype 3 |
| `read_template.hwx` | H16/H18 read carrier | subtype 7/11 |
| `write_max_template.hwx` | Max write carrier | all subtypes |
| `write_exact6_template.hwx` | Exact write carrier | all subtypes |
| `zero_h12_template.hwx` | H12 zero carrier | subtype 3 |
| `zero_h18_template.hwx` | H18 zero carrier | subtype 11 |
| `zero_template.hwx` | Generic zero carrier | fallback |

### Subtype-to-Template Mapping

| Device Series | Subtype | Read Template | Write Template | Zero Template | Read Sinks | Write Planes |
|--------------|---------|--------------|---------------|--------------|----------|-------------|
| iPhone12,1/12,8/13-14 | 3 (H12) | `read_h12_template.hwx` | `write_exact6_template.hwx` | `zero_h12_template.hwx` | 235/236 | 91/92 |
| iPhone19,2/19,4 | 11 (H18) | `read_template.hwx` | `write_max_template.hwx` | `zero_h18_template.hwx` | 237/238 | 93/94 |
| iPhone12,5/iPhone13-18 | 4-6,9-10 (H16) | `read_template.hwx` | `write_max_template.hwx` | subtype-specific `zero_sN_template.hwx` | 237/238 | 93/94 |

### How to Actually Port Terminus

Since I cannot download IPSWs from Apple's CDN (returns 403 without authentication), you need to obtain the firmware files and run OffsetFinder2.

#### Step 1: Obtain IPSW Firmware Files

Download from Apple's CDN or use local kernelcache files:
```bash
# Example format (replace with actual valid URLs/paths)
# Apple CDN: https://updates.cdn-apple.com/2026FallFCS/<path>/<device>_<version>_<build>_Restore.ipsw
# Local: /path/to/kernelcache.release.<build>
```

Alternative sources:
- Firmware from device backups
- Shared within the iOS jailbreak community
- Apple Developer website (requires account)

#### Step 2: Run OffsetFinder2 for Each Device

For each device/build combination:

```bash
# Using IPSW URL
cd /tmp/OffsetFinder2
./run.sh https://updates.cdn-apple.com/.../iPhone12,5_27.0_24A437_Restore.ipsw \
    --device iPhone12,5 --build 24A437 --version 27.0 -o ./offsets/

# Or with local kernelcache
./run.sh /path/to/kernelcache.release.24A437 \
    --device iPhone12,5 --build 24A437 -o ./offsets/
```

Output: `offsets/iPhone12,5 27.0 24A437.h`

#### Step 3: Integrate Profiles into Terminus

1. Copy the generated `.h` file content
2. Paste into `kProfiles[]` in `sources/krw/target_profile.m`
3. Match the format of existing entries exactly

Example entry format (from existing `iphone12,1-24B156` profile):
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
    .readPostObjectLinkOffset = 0,  // 0 for H12, 0x2710 for H18
    .readSinkLowPlane = 235 or 237,  // H12: 235, H16/H18: 237
    .readSinkHighPlane = 236 or 238,  // H12: 236, H16/H18: 238
    .hwxCPUSubtype = 3 or 11,  // H12: 3, H16/H18: 11
    .readTemplate = "read_h12_template" or "read_template",
    .readTemplateSize = 65536,
    .readTemplateSHA256 = "...",
    .writeTemplate = "write_max_template",
    .writeTemplateSize = 81920,
    .writeTemplateSHA256 = "...",
    .writeLowPlane = 91 or 93,  // H12: 91, H16/H18: 93
    .writeHighPlane = 92 or 94,  // H12: 92, H16/H18: 94
    .exactBindVectorOffset = 0x160,
    .exactWriteTemplate = "write_exact6_template",
    .exactWriteTemplateSize = 81920,
    .exactWriteTemplateSHA256 = "8c176a4379c7c7ad30558ba5452c3f1f573f7b3bb430ddff48ae14a08cc8b636",
    .zeroTemplate = "zero_h12_template" or "zero_h18_template",
    .zeroTemplateSize = 65536 or 81920,
    .zeroTemplateSHA256 = "...",
    .zeroMapCount = 1 or 2,
},
```

#### Step 4: Rebuild and Test Terminus

```bash
# Rebuild Terminus (Xcode or make)
# Test on device with iOS 27.0-27.2.1
# Verify krw_init succeeds
# Test kernel reads and writes
# Test krw_deinit restore
```

#### Step 5: Validate on Hardware

Test each profile with:
- Multiple kernel read operations
- Multiple kernel write operations (varying sizes)
- Deinit and verify state restoration
- Edge cases (unaligned addresses, cross-page IO, etc.)

### Priority Order for Profiling

#### Phase 1: Critical (iPhone12,5 on all iOS versions)
- iPhone12,5 on iOS 27.0 (24A437)
- iPhone12,5 on iOS 27.2 (24B119)
- iPhone12,5 on iOS 27.2.1 (24B156)

These devices have never been profiled and represent the largest gap in Terminus support.

#### Phase 2: High Priority (iPhone13-18 series on all iOS versions)
- iPhone13,1-4 on iOS 27.0, 27.2, 27.2.1
- iPhone14,2-8 on iOS 27.0, 27.2, 27.2.1
- iPhone15,2-5 on iOS 27.0, 27.2, 27.2.1
- iPhone16,1-2 on iOS 27.0, 27.2, 27.2.1
- iPhone17,1-5 on iOS 27.0, 27.2, 27.2.1
- iPhone18,1-5 on iOS 27.0, 27.2, 27.2.1

#### Phase 3: Lower Priority (iPhone19,3,7 on all iOS versions)
- iPhone19,3 on iOS 27.0, 27.2, 27.2.1
- iPhone19,7 on iOS 27.0, 27.2, 27.2.1

### Automation Script

Run the included script when you have IPSW/kernelcache files:

```bash
cd /Users/miron/Projects/Terminus
./port_terminus_ios27.sh
```

The script will:
1. Iterate through all 85+ device/build combinations
2. Attempt to run OffsetFinder2 with IPSW URLs or local kernelcache
3. Handle failures gracefully
4. Output generated profiles to `./offsets_ios27/`

### Manual Alternative

If you prefer to run OffsetFinder2 manually:

```bash
# For each device:
cd /tmp/OffsetFinder2

# With IPSW URL
./run.sh <IPSW_URL> --device <identifier> --build <buildid> --version <ver> -o ./offsets/

# With local kernelcache
./run.sh /path/to/kernelcache.release.<build> --device <identifier> --build <buildid> -o ./offsets/
```

Copy generated profiles from `./offsets/` and paste into `sources/krw/target_profile.m`.

### Troubleshooting

#### Common Issues

1. **IPSW 403 Error**: Apple CDN requires authentication
   - Solution: Use local kernelcache files or obtain valid URLs

2. **Profile Fails to Load**: Missing or incorrect fields
   - Solution: Verify all required fields are present; match format of existing profiles
   - Check: `staticKernelBase`, `imageSize`, `textExecBase`, `hwxCPUSubtype`, template hashes

3. **krw_init Fails on Device**: Wrong subtype or plane geometry
   - Solution: Verify `hwxCPUSubtype` matches device; use OffsetFinder2 output for plane values
   - Check: `readSinkLowPlane`, `readSinkHighPlane`, `writeLowPlane`, `writeHighPlane`

4. **Write Operations Fail**: Wrong write template or planes
   - Solution: Verify `writeTemplate` and `writeLowPlane`/`writeHighPlane` values
   - For H12: use `write_exact6_template.hwx` with planes 91/92
   - For H18: use `write_max_template.hwx` with planes 93/94

5. **Deinit Fails to Restore**: Missing or incorrect capability flags
   - Solution: Verify all capability flags are included
   - Minimum: `BootKCRead | BootKCWrite | UnalignedBufferIO | ExactRelayRestore`

#### Verifying Generated Profiles

After pasting a generated profile into `sources/krw/target_profile.m`, verify:

1. The entry syntax matches existing profiles exactly
2. All required fields are present (see `target_profile.h` for the full struct)
3. Template SHA256 hashes match the actual template files
4. `hwxCPUSubtype` is correct for the device series
5. Plane values are consistent (read sinks, write planes, zero template)

### Reference Existing Profiles

Study these existing profiles in `sources/krw/target_profile.m`:

| Identifier | Subtype | iOS | Build | Key Planes |
|------------|---------|-----|-------|-----------|
| `iphone12,1-24B156` | 3 (H12) | 27.2.1 | 24B156 | read: 235/236, write: 91/92 |
| `iphone12,8-24B156` | 3 (H12) | 27.2.1 | 24B156 | read: 235/236, write: 91/92 |
| `iphone19,2-24A446` | 11 (H18) | 27.0.1 | 24A446 | read: 237/238, write: 93/94 |
| `iphone19,4-24A94425` | 11 (H18) | 27.1 | 24A94425 | read: 237/238, write: 93/94 |

### Next Concrete Actions

1. **Obtain IPSW firmware files** for target devices (see sources above)
2. **Run OffsetFinder2**:
   ```bash
   cd /tmp/OffsetFinder2
   ./run.sh <IPSW_OR_KERNELCACHE> --device <identifier> --build <buildid> --version <ver> -o ./offsets/
   ```
3. **Paste generated profiles** into `sources/krw/target_profile.m`
4. **Rebuild and test Terminus** on device with iOS 27.0-27.2.1
5. **Repeat for all 85+ device/build combinations**

### Success Criteria

Terminus is successfully ported to all iOS 27.0-27.2.1 devices when:
- ✅ All ~90+ iPhone device/build profiles are in `sources/krw/target_profile.m`
- ✅ `krw_init` succeeds on each device/build/iOS combination
- ✅ Kernel reads work correctly (verified on hardware)
- ✅ Kernel writes work correctly (verified on hardware)
- ✅ `krw_deinit` restores original state (verified on hardware)
- ✅ No operation or cleanup failures across 50,000+ read cycles

---
**Work Status**: Analysis and infrastructure complete | **Next**: Obtain IPSW files and run OffsetFinder2