RAMFS_COPY_BIN='fitblk fit_check_sign'

REQUIRE_IMAGE_METADATA=1

platform_check_image() {
	local board=$(board_name)

	[ "$#" -gt 1 ] && return 1

	case "$board" in
	youhua,pt1500-h10-2p5g|\
	youhua,pt1500-h01-2p5g|\
	youhua,pt1570-h10-cu-2p5g|\
	youhua,pt1570-h10-ct-2p5g|\
	youhua,pt1570-r10-4ge|\
	tianyi,tyfza1-2p5g|\
	tianyi,tyfza1-4ge|\
	tianyi,tyfza1-2p5g-asic|\
	tianyi,tyfza1-4ge-asic|\
	tianyi,tyfca1-2p5g)
		fit_check_image "$1"
		;;
	*)
		echo "Unsupported board: $board" >&2
		return 1
		;;
	esac
}

platform_do_upgrade() {
	local board=$(board_name)

	case "$board" in
	youhua,pt1500-h10-2p5g|\
	youhua,pt1500-h01-2p5g|\
	youhua,pt1570-h10-cu-2p5g|\
	youhua,pt1570-h10-ct-2p5g|\
	youhua,pt1570-r10-4ge|\
	tianyi,tyfza1-2p5g|\
	tianyi,tyfza1-4ge|\
	tianyi,tyfza1-2p5g-asic|\
	tianyi,tyfza1-4ge-asic|\
	tianyi,tyfca1-2p5g)
		# All RTL9617C profiles store factory data beside the FIT volume.
		# Refuse alternate formats or an unexpected boot device, even with -F.
		fit_check_image "$1" || return 1
		unset CI_METHOD CI_KERNPART CI_KERNVOLID CI_UBIPART
		unset CI_KERN_UBIPART CI_ROOT_UBIPART CI_DATA_UBIPART
		export_fitblk_bootdev
		if [ "$CI_METHOD" != ubi ] || [ "$CI_UBIPART" != ubi_device ] ||
		   [ "$CI_KERNPART" != fit ]; then
			echo "Unexpected RTL9617C FIT boot device; refusing upgrade" >&2
			return 1
		fi
		export CI_UBI_NO_FORMAT=1
		export CI_ROOTPART=rootfs
		# Use the already validated UBI target instead of resolving it again.
		fit_release_dev /dev/fit0 || return 1
		fit_release_dev /dev/fitrw || return 1
		nand_do_upgrade "$1"
		;;
	*)
		echo "Unsupported board: $board" >&2
		return 1
		;;
	esac
}
