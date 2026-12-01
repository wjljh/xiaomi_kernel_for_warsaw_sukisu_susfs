### AnyKernel3 Ramdisk Mod Script
## osm0sis @ xda-developers

### AnyKernel setup
# global properties
properties() { '
kernel.string=Linux version 6.6.142-android15-8-wjljh-2026y12m1d-nova-kpm-4k | REDMI K90 Ultra (warsaw) | SukiSU Nova 35048 + SuSFS v2.4.0 | KernelPatch e00
do.devicecheck=0
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
do.check_boot_version=0
device.name1=
device.name2=
device.name3=
device.name4=
device.name5=
supported.versions=
supported.patchlevels=
supported.vendorpatchlevels=
keycheck.timeout=10
'; } # end properties


### AnyKernel install
## boot shell variables
# --- A/B partition auto-detect (bypass ak3-core slot logic) ---
slotsuffix="$(getprop ro.boot.slot_suffix 2>/dev/null)"
[ "$slotsuffix" ] || slotsuffix="$(grep -o "androidboot.slot_suffix=[^ ]*" /proc/cmdline 2>/dev/null | cut -d= -f2)"
[ "$slotsuffix" ] || slotsuffix="_a"
block="/dev/block/by-name/boot$slotsuffix"
is_slot_device=0
ramdisk_compression=auto
patch_vbmeta_flag=auto
no_magisk_check=1

# import functions/variables and setup patching - see for reference (DO NOT REMOVE)
. tools/ak3-core.sh

# GKI check
kernel_version=$(cat /proc/version | awk -F '-' '{print $1}' | awk '{print $3}')
case $kernel_version in
    5.10*) ksu_supported=true ;;
    5.15*) ksu_supported=true ;;
    6.1*) ksu_supported=true ;;
    6.6*) ksu_supported=true ;;
    6.12*) ksu_supported=true ;;
    *) ksu_supported=false ;;
esac

ui_print " " "  -> Kernel 6.6.142 Supported: $ksu_supported"
$ksu_supported || abort "  -> Non-GKI device, abort."

# boot install
split_boot

if [ -f "$SPLITIMG/ramdisk.cpio" ]; then
    unpack_ramdisk
    write_boot
else
    flash_boot
fi

ui_print " "
ui_print "v1.1 正式版 | 修复安全模式误触发（开机后音量下键不再计数）"
ui_print " "
ui_print "其实现在也不知道该说啥了，那就这样吧😋"
ui_print " "
ui_print "欢迎使用 v1.1 (6.6.142-android15-8-wjljh-2026y12m1d-nova-kpm-4k) ! "
ui_print " "
ui_print "最后，此内核仅在 REDMI K90 Ultra (warsaw) 上进行过开机测试，其他机型请务必准备好原厂boot以防变砖/开机后的突发情况等"
ui_print " "