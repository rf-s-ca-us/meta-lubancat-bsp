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
