# iOS 27.0-27.2.1 Device Support Analysis for Terminus

## Overview
Terminus supports iOS 27.0 through 27.2.1, but requires exact device/build profiles. The OffsetFinder2 tool (https://github.com/c22dev/OffsetFinder2) can generate these profiles from IPSW firmware files or kernelcache files.

## Currently Supported Device/Build Pairs (from Terminus readme)
| Device | iOS Version | Build | Identifier |
|---|---|---|---|
| iPad mini (A17 Pro) | 27.2.1 | 24B156 | `iPad16,1` |
| iPhone 11 | 27.2.1 | 24B156 | `iPhone12,1` |
| iPhone 11 Pro | 27.2.1 | 24B156 | `iPhone12,3` |
| iPhone SE (2nd gen) | 27.0.1 | 24A446 | `iPhone12,8` |
| iPhone SE (2nd gen) | 27.2.1 | 24B156 | `iPhone12,8` |
| iPhone 18 Pro | 27.0.1 | 24A446 | `iPhone19,2` |
| iPhone Duo | 27.1 | 24A94425 | `iPhone19,4` |

## All iPhone Devices for iOS 27.0-27.2.1 (from IPSW API)

### iOS 27.0 (build 24A437)
| Device Identifier | iOS Version |
|---|---|
| iPhone12,1 | 27.0 |
| iPhone12,3 | 27.0 |
| iPhone12,5 | 27.0 |
| iPhone12,8 | 27.0 |
| iPhone13,1 | 27.0 |
| iPhone13,2 | 27.0 |
| iPhone13,3 | 27.0 |
| iPhone13,4 | 27.0 |
| iPhone14,2 | 27.0 |
| iPhone14,3 | 27.0 |
| iPhone14,4 | 27.0 |
| iPhone14,5 | 27.0 |
| iPhone14,6 | 27.0 |
| iPhone14,7 | 27.0 |
| iPhone14,8 | 27.0 |
| iPhone15,2 | 27.0 |
| iPhone15,3 | 27.0 |
| iPhone15,4 | 27.0 |
| iPhone15,5 | 27.0 |
| iPhone16,1 | 27.0 |
| iPhone16,2 | 27.0 |
| iPhone17,1 | 27.0 |
| iPhone17,2 | 27.0 |
| iPhone17,3 | 27.0 |
| iPhone17,4 | 27.0 |
| iPhone17,5 | 27.0 |
| iPhone18,1 | 27.0 |
| iPhone18,2 | 27.0 |
| iPhone18,3 | 27.0 |
| iPhone18,4 | 27.0 |
| iPhone18,5 | 27.0 |
| iPhone19,2 | 27.0 |
| iPhone19,3 | 27.0 |
| iPhone19,7 | 27.0 |

### iOS 27.1 (build 24A94425)
| Device Identifier | iOS Version |
|---|---|
| iPhone19,4 | 27.1 |

### iOS 27.2 (build 24B119)
| Device Identifier | iOS Version |
|---|---|
| iPhone12,1 | 27.2 |
| iPhone12,3 | 27.2 |
| iPhone12,5 | 27.2 |
| iPhone12,8 | 27.2 |
| iPhone13,1 | 27.2 |
| iPhone13,2 | 27.2 |
| iPhone13,3 | 27.2 |
| iPhone13,4 | 27.2 |
| iPhone14,2 | 27.2 |
| iPhone14,3 | 27.2 |
| iPhone14,4 | 27.2 |
| iPhone14,5 | 27.2 |
| iPhone14,6 | 27.2 |
| iPhone14,7 | 27.2 |
| iPhone14,8 | 27.2 |
| iPhone15,2 | 27.2 |
| iPhone15,3 | 27.2 |
| iPhone15,4 | 27.2 |
| iPhone15,5 | 27.2 |
| iPhone16,1 | 27.2 |
| iPhone16,2 | 27.2 |
| iPhone17,1 | 27.2 |
| iPhone17,2 | 27.2 |
| iPhone17,3 | 27.2 |
| iPhone17,4 | 27.2 |
| iPhone17,5 | 27.2 |
| iPhone18,1 | 27.2 |
| iPhone18,2 | 27.2 |
| iPhone18,3 | 27.2 |
| iPhone18,4 | 27.2 |
| iPhone18,5 | 27.2 |
| iPhone19,2 | 27.2 |
| iPhone19,3 | 27.2 |
| iPhone19,4 | 27.2 (build 24B91020) |
| iPhone19,7 | 27.2 |

### iOS 27.2.1 (build 24B156)
| Device Identifier | iOS Version |
|---|---|
| iPhone12,1 | 27.2.1 |
| iPhone12,3 | 27.2.1 |
| iPhone12,5 | 27.2.1 |
| iPhone12,8 | 27.2.1 |
| iPhone13,1 | 27.2.1 |
| iPhone13,2 | 27.2.1 |
| iPhone13,3 | 27.2.1 |
| iPhone13,4 | 27.2.1 |
| iPhone14,2 | 27.2.1 |
| iPhone14,3 | 27.2.1 |
| iPhone14,4 | 27.2.1 |
| iPhone14,5 | 27.2.1 |
| iPhone14,6 | 27.2.1 |
| iPhone14,7 | 27.2.1 |
| iPhone14,8 | 27.2.1 |
| iPhone15,2 | 27.2.1 |
| iPhone15,3 | 27.2.1 |
| iPhone15,4 | 27.2.1 |
| iPhone15,5 | 27.2.1 |
| iPhone16,1 | 27.2.1 |
| iPhone16,2 | 27.2.1 |
| iPhone17,1 | 27.2.1 |
| iPhone17,2 | 27.2.1 |
| iPhone17,3 | 27.2.1 |
| iPhone17,4 | 27.2.1 |
| iPhone17,5 | 27.2.1 |
| iPhone18,1 | 27.2.1 |
| iPhone18,2 | 27.2.1 |
| iPhone18,3 | 27.2.1 |
| iPhone18,4 | 27.2.1 |
| iPhone18,5 | 27.2.1 |
| iPhone19,2 | 27.2.1 |
| iPhone19,3 | 27.2.1 |
| iPhone19,4 | 27.2.1 (build 24B91034) |
| iPhone19,7 | 27.2.1 |

Total unique device/build combinations: ~90+ 

## OffsetFinder2 Usage Framework

The OffsetFinder2 tool generates C struct entries for `kProfiles[]` in `sources/krw/target_profile.m`. Each entry requires:

### Required Information from OffsetFinder2
- `staticKernelBase` - KASLR slide base address
- `imageSize` - Kernel image size
- `textExecBase` - Executable text base
- `traceRingBase` / `traceRingCounter` - Trace ring addresses
- `scratchBase` / `scratchSize` - Scratch window
- `hostVMInfo64ControlBase` / `hostVMInfo64DataBase` - VM info cache
- `bulkReadControlBase` / `bulkReadDataBase` - Bulk read cache
- `hwxCPUSubtype` - ANE CPU subtype (H12, H16, H18, etc.)
- `readSinkLowPlane` / `readSinkHighPlane` - Read sink planes
- `writeLowPlane` / `writeHighPlane` - Write/uppermax planes
- `readPostObjectLinkOffset` - Post-object link offset
- `exactBindVectorOffset` - Usually 0x160
- Template hashes (SHA256)
- `zeroTemplate` / `zeroMapCount` - Zero carrier

### Command to Generate Profile
```bash
# Using IPSW URL (requires ipsw CLI)
./run.sh https://updates.cdn-apple.com/.../iPhone12,1_27.0.1_24A437_Restore.ipsw

# Or with specific options
./run.sh https://.../iPhone12,1_27.0.1_24A437_Restore.ipsw --device iPhone12,1 --build 24A437 --version 27.0.1
```

### Output Format
The tool writes a `.h` file containing a C struct initializer that needs to be pasted into `kProfiles[]` in `sources/krw/target_profile.m`.

Example output (from existing profile):
```c
{
    .identifier = "iphone12,1-24B156",
    .machine = "iPhone12,1",
    .build = "24B156",
    .capabilities = KRWCapabilityBootKCRead |
        KRWCapabilityBootKCWrite |
        ...,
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

## How to Add New Device Support

### Step 1: Obtain IPSW
Download the IPSW for the target device/build from Apple's firmware CDN.

### Step 2: Run OffsetFinder2
```bash
cd /tmp/OffsetFinder2
./run.sh <IPSW_URL> [--device <identifier>] [--build <buildid>] [--version <ver>] -o ./offsets/
```

### Step 3: Paste Generated Profile
Copy the generated `.h` file content and paste it into `kProfiles[]` in `sources/krw/target_profile.m`.

### Step 4: Rebuild Terminus
Reboot the device and test Terminus functionality.

## Existing Profiles in Repository
The following profiles are already in `sources/krw/target_profile.m`:
- `ipad16,1-24B156` - iPad mini (A17 Pro) on 27.2.1
- `iphone12,1-24B156` - iPhone 11 on 27.2.1
- `iphone12,3-24B156` - iPhone 11 Pro on 27.2.1
- `iphone12,8-24B156` - iPhone SE 2nd gen on 27.2.1
- `iphone12,8-24A446` - iPhone SE 2nd gen on 27.0.1
- `iphone19,2-24A446` - iPhone 18 Pro on 27.0.1
- `iphone19,4-24A94425` - iPhone Duo on 27.1
- `iphone19,4-24C65` - iPhone Duo on 27.3 (partial lifecycle)

## Unsupported Devices (Requires OffsetFinder2 Run)
These device/build combinations exist for iOS 27.0-27.2.1 but don't have Terminus profiles yet:
- iPhone12,5 on 27.0/27.2/27.2.1
- iPhone13,1-4 on all iOS versions
- iPhone14,2-8 on all iOS versions
- iPhone15,2-5 on all iOS versions
- iPhone16,1-2 on all iOS versions
- iPhone17,1-5 on all iOS versions
- iPhone18,1-5 on all iOS versions
- iPhone19,3 on all iOS versions
- iPhone19,7 on all iOS versions

## Dependencies for OffsetFinder2
- Python3 with capstone module: `pip3 install capstone`
- ipsw CLI: `brew install blacktop/tap/ipsw`
- Terminus resources in `terminus/resources/`

## Notes
- Each device/build combination may have different ANE subtypes (H12, H16, H18)
- Plane geometries vary between devices
- Kernel addresses are KASLR-dependent and exact to the build
- Some devices may require compiler-clone transport for ANE models