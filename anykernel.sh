# AnyKernel3 Ramdisk Mod Script
# osm0sis @ xda-developers

## AnyKernel setup
# begin properties
properties() { '
kernel.string=Droidspaces cepheus 4.14 KSU-Next
do.devicecheck=1
do.modules=0
do.systemless=0
do.cleanup=1
do.cleanuponabort=0
device.name1=cepheus
device.name2=Cepheus
device.name3=cepheus-user
device.name4=Mi 9
device.name5=Mi9
supported.versions=16
supported.patchlevels=
'; } # end properties

# shell variables
BLOCK=auto;
IS_SLOT_DEVICE=auto;
RAMDISK_COMPRESSION=auto;


## AnyKernel methods (DO NOT CHANGE)
# import patching functions/variables - see for reference
. tools/ak3-core.sh;


## AnyKernel install
split_boot;

# Force systemd to use cgroup v1 so Docker/runc uses the legacy devices
# controller instead of BPF_CGROUP_DEVICE (unsupported on this 4.14 kernel).
patch_cmdline systemd.unified_cgroup_hierarchy "systemd.unified_cgroup_hierarchy=0";

mv $home/rd-new.cpio $home/ramdisk-new.cpio

flash_boot;
## end install
