# LubanCat RK3566 6 分区真 A/B 镜像后处理与槽位容量门禁类。
# 由 conf/machine/rk3566-lubancat.conf 经 IMAGE_CLASSES 注入，使通用底座镜像
# os-image-base.bb 保持 100% 硬件无关。

# 不再生成冗余 rootfs.tar.gz；CI 镜像内容自查改为 debugfs 直接读取 rootfs.ext4。
IMAGE_FSTYPES:remove = "tar.gz"

# CI OTA 快轨可置 LUBANCAT_FLASH_IMAGES = "0" 跳过整盘 wic/update.img 打包；
# 默认 "1" 保持本地与全量烧录轨行为不变。
LUBANCAT_FLASH_IMAGES ?= "1"
IMAGE_FSTYPES:remove = "${@'wic' if d.getVar('LUBANCAT_FLASH_IMAGES') == '0' else ''}"

# 本板无 UFS；meta-rockchip 用分号紧连拼接 IMAGE_POSTPROCESS_COMMAND，空函数覆写禁用。
do_image_wic_ufs() {
	:
}

python () {
    import os
    import re

    wks_file = d.getVar("WKS_FILE") or ""
    if "lubancat-ab" not in wks_file:
        return

    wks = bb.utils.which(d.getVar("BBPATH"), os.path.join("wic", wks_file))
    if not wks or not os.path.isfile(wks):
        bb.fatal("找不到 A/B 分区表: wic/%s (BBPATH=%s)" % (wks_file, d.getVar("BBPATH")))

    sizes = []
    with open(wks, "r", encoding="utf-8") as handle:
        for raw in handle:
            line = raw.split("#", 1)[0]
            if "--part-name rootfs_a" not in line and "--part-name rootfs_b" not in line:
                continue
            match = re.search(r"--fixed-size\s+(\d+)[kK](?:\s|$)", line)
            if not match:
                bb.fatal("rootfs 槽缺少 --fixed-size <KiB>k: %s" % raw.rstrip())
            sizes.append(int(match.group(1)))

    if len(sizes) != 2 or sizes[0] != sizes[1]:
        bb.fatal("rootfs_a 与 rootfs_b 的 --fixed-size 必须相同且各有一个,实为 %s" % sizes)

    slot = sizes[0]
    d.setVar("IMAGE_ROOTFS_MAXSIZE", str(slot))
    bb.note("A/B rootfs 槽上限 %d KiB (wks=%s)" % (slot, wks))
}

# OTA 快轨(LUBANCAT_FLASH_IMAGES="0")跳过 Rockchip parameter 与 update.img 打包。
# 用 :prepend + return 0 而不依赖 IMAGE_POSTPROCESS_COMMAND:remove,因为
# meta-rockchip 用分号紧连拼接(" do_image_wic_ufs;gen_rkparameter;"),
# 按空白分词的 :remove 会静默失效。
gen_rkparameter:prepend() {
	if [ "${LUBANCAT_FLASH_IMAGES}" = "0" ]; then
		bbnote "LUBANCAT_FLASH_IMAGES=0 (OTA 快轨),跳过 gen_rkparameter"
		return 0
	fi
}

gen_rkupdateimg:prepend() {
	if [ "${LUBANCAT_FLASH_IMAGES}" = "0" ]; then
		bbnote "LUBANCAT_FLASH_IMAGES=0 (OTA 快轨),跳过 gen_rkupdateimg"
		return 0
	fi
}

# meta-rockchip 的 gen_rkparameter 只输出 `uuid: rootfs=...`,适用它默认的
# 单槽 `rootfs` 分区。本镜像将分区改名为 rootfs_a/rootfs_b 后,
# RKDevTool 会按分区名精确匹配 UUID;旧键匹配不上,两槽就会获得随机
# PARTUUID,而 boot.img 仍按 RK_ROOTDEV_UUID 找根分区,导致启动卡在 rootwait。
#
# 直接追加到 class 的 parameter 生成函数末尾,保证修正发生在
# IMAGE_POSTPROCESS_COMMAND 中下一步 gen_rkupdateimg 打包之前。
gen_rkparameter:append() {
	parameter="${IMGDEPLOYDIR}/${IMAGE_LINK_NAME}.parameter"
	boot_image="${DEPLOY_DIR_IMAGE}/boot.img"

	[ -s "$parameter" ] || bbfatal "Rockchip parameter 未生成: $parameter"
	grep -Fq '(rootfs_a)' "$parameter" || bbfatal "parameter 缺 rootfs_a 分区"
	grep -Fq '(rootfs_b)' "$parameter" || bbfatal "parameter 缺 rootfs_b 分区"
	grep -qx "uuid: rootfs=${RK_ROOTDEV_UUID}" "$parameter" \
		|| bbfatal "meta-rockchip 的 rootfs UUID 输出已变,拒绝静默重写"

	sed -i '/^uuid: rootfs=/d' "$parameter"
	echo "uuid: rootfs_a=${RK_ROOTDEV_UUID}" >> "$parameter"
	echo "uuid: rootfs_b=${RK_ROOTDEV_B_UUID}" >> "$parameter"

	# boot.img 上的 root= 用 PARTUUID 前缀匹配。在打包前直接问最终
	# boot 产物,防止 parameter 修好了但内核仍指向另一个 UUID。
	rootdev_prefix=$(echo "${RK_ROOTDEV_UUID}" | cut -d- -f1-2)
	strings "$boot_image" | grep -Fq "root=PARTUUID=$rootdev_prefix" \
		|| bbfatal "boot.img 的 root=PARTUUID 与 rootfs_a 不一致"
}
