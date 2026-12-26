#!/bin/bash
# Port Terminus to all iOS 27.0-27.2.1 devices using OffsetFinder2
# This script automates the process of generating target profiles
# Requires IPSW firmware files or local kernelcache files

set -e

OFFSET_FINDER="/tmp/OffsetFinder2/run.sh"
TEMPLATES="/Users/miron/Projects/Terminus/resources"
PROFILES="/Users/miron/Projects/Terminus/sources/krw"
OUTPUT_DIR="./offsets_ios27"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Device/build combinations for iOS 27.0-27.2.1
# Format: VERSION="BUILDID DEVICE1 DEVICE2 ..."
declare -A DEVICES=(
    ["27.0"]="24A437 iPhone12,1 iPhone12,3 iPhone12,5 iPhone12,8 iPhone13,1 iPhone13,2 iPhone13,3 iPhone13,4 iPhone14,2 iPhone14,3 iPhone14,4 iPhone14,5 iPhone14,6 iPhone14,7 iPhone14,8 iPhone15,2 iPhone15,3 iPhone15,4 iPhone15,5 iPhone16,1 iPhone16,2 iPhone17,1 iPhone17,2 iPhone17,3 iPhone17,4 iPhone17,5 iPhone18,1 iPhone18,2 iPhone18,3 iPhone18,4 iPhone18,5 iPhone19,2 iPhone19,3 iPhone19,7"
    ["27.1"]="24A94425 iPhone19,4"
    ["27.2"]="24B119 iPhone12,1 iPhone12,3 iPhone12,5 iPhone12,8 iPhone13,1 iPhone13,2 iPhone13,3 iPhone13,4 iPhone14,2 iPhone14,3 iPhone14,4 iPhone14,5 iPhone14,6 iPhone14,7 iPhone14,8 iPhone15,2 iPhone15,3 iPhone15,4 iPhone15,5 iPhone16,1 iPhone16,2 iPhone17,1 iPhone17,2 iPhone17,3 iPhone17,4 iPhone17,5 iPhone18,1 iPhone18,2 iPhone18,3 iPhone18,4 iPhone18,5 iPhone19,2 iPhone19,3 iPhone19,4 iPhone19,7"
    ["27.2.1"]="24B156 iPhone12,1 iPhone12,3 iPhone12,5 iPhone12,8 iPhone13,1 iPhone13,2 iPhone13,3 iPhone13,4 iPhone14,2 iPhone14,3 iPhone14,4 iPhone14,5 iPhone14,6 iPhone14,7 iPhone14,8 iPhone15,2 iPhone15,3 iPhone15,4 iPhone15,5 iPhone16,1 iPhone16,2 iPhone17,1 iPhone17,2 iPhone17,3 iPhone17,4 iPhone17,5 iPhone18,1 iPhone18,2 iPhone18,3 iPhone18,4 iPhone18,5 iPhone19,2 iPhone19,3 iPhone19,4 iPhone19,7"
)

# Architecture/subtype mapping
# H12 (subtype 3): iPhone12,1, iPhone12,8, iPhone13-14 series
# H18 (subtype 11): iPhone19,2, iPhone19,4
# H16 (subtypes 4-6, 9-10): some iPhone12,5 and iPhone13-18

echo "=== Terminus iOS 27.0-27.2.1 Porting Tool ==="
echo "OffsetFinder2: https://github.com/c22dev/OffsetFinder2"
echo ""

# Process each iOS version
for VERSION in "${!DEVICES[@]}"; do
    IFS=' ' read -r BUILDID DEVICES_LIST <<< "${DEVICES[$VERSION]}"
    
    echo "=========================================="
    echo "Processing iOS $VERSION (build $BUILDID)"
    echo "=========================================="
    
    for DEVICE in $DEVICES_LIST; do
        echo "--- Processing $DEVICE on iOS $VERSION ---"
        
        # Determine the IPSW URL or kernelcache path
        # The user needs to provide these - we construct the typical Apple CDN URL
        IPSW_URL="https://updates.cdn-apple.com/2026FallFCS/PLACEHOLDER/${DEVICE}_${VERSION}_${BUILDID}_Restore.ipsw"
        
        # Ask user if they want to use IPSW or local kernelcache
        echo "  Would you like to:"
        echo "  1) Download from Apple CDN (requires valid URL/auth)"
        echo "  2) Use local kernelcache file"
        echo "  3) Skip (profile already exists)"
        read -r choice
        
        case "$choice" in
            1)
                # Try to run offset finder with IPSW
                echo "  Running OffsetFinder2 with IPSW: $IPSW_URL"
                cd /tmp/OffsetFinder2
                "$OFFSET_FINDER" "$IPSW_URL" --device "$DEVICE" --build "$BUILDID" --version "$VERSION" -o "$OUTPUT_DIR/" 2>&1 || {
                    echo "  ! Failed with IPSW URL, trying alternative approach..."
                    # Maybe the URL format is different; ask for custom path
                    read -r -p "  Enter full IPSW path or kernelcache path: " KC_PATH
                    if [ -f "$KC_PATH" ]; then
                        cd /tmp/OffsetFinder2
                        "$OFFSET_FINDER" "$KC_PATH" --device "$DEVICE" --build "$BUILDID" -o "$OUTPUT_DIR/" 2>&1 || echo "  ! Failed"
                    else
                        echo "  ! File not found: $KC_PATH"
                    fi
                }
                ;;
            2)
                # Use local kernelcache
                read -r -p "  Enter path to kernelcache.release file: " KC_PATH
                if [ -f "$KC_PATH" ]; then
                    cd /tmp/OffsetFinder2
                    "$OFFSET_FINDER" "$KC_PATH" --device "$DEVICE" --build "$BUILDID" -o "$OUTPUT_DIR/" 2>&1 || echo "  ! Failed"
                else
                    echo "  ! File not found: $KC_PATH"
                fi
                ;;
            3)
                echo "  --- Skipping $DEVICE ---"
                ;;
            *)
                echo "  --- Invalid choice, skipping ---"
                ;;
        esac
        
        echo ""
    done
done

echo "=== Porting Complete ==="
echo "Generated profiles are in: $OUTPUT_DIR/"
echo "Please review and paste entries into sources/krw/target_profile.m"
echo ""
echo "Known subtype mappings:"
echo "  H12 (subtype 3): iPhone12,1/12,8/13-14 - readSink 235/236, write 91/92, zero_h12_template"
echo "  H18 (subtype 11): iPhone19,2/19,4 - readSink 237/238, write 93/94, zero_h18_template"
echo "  H16 (subtypes 4-6, 9-10): readSink/writes vary - see OffsetFinder2 output"