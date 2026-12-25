SUMMARY = "LubanCat RK3566 板级 ota-device-service 配置文件"
DESCRIPTION = "向镜像安装板级 /etc/ota-device/config.json（渠道地址、NBD 探测路径、\
五项升级后自检清单与重启前钩子），将板级策略与硬件无关的 ota-device-service 解耦。"

LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

OTA_BASE_URL ??= "https://pub-b68514853b324ecaa66d426bae01a369.r2.dev"
OTA_CHANNEL ??= "stable-v2"
OTA_AUTO_POLL ??= "false"
# 现有已烧录 6 分区表的 rootfs_a/b (6729594 KiB) 非 4 KiB 整数倍，RAUC adaptive
# 索引会报错退化为全量 NBD 拉取并在家宽链路卡死；默认走压缩整包下载安装（稳定 ~6min），
# 待整盘重烧改为 4 KiB 对齐分区后可置 OTA_PREFER_STREAMING = "true" 恢复流式差分。
OTA_PREFER_STREAMING ??= "false"

SRC_URI = "file://config.json.in"

do_install[vardeps] += "OTA_BASE_URL OTA_CHANNEL OTA_AUTO_POLL OTA_PREFER_STREAMING"

do_install() {
	install -d ${D}${sysconfdir}/ota-device
	sed -e 's,@OTA_BASE_URL@,${OTA_BASE_URL},g' \
	    -e 's,@OTA_CHANNEL@,${OTA_CHANNEL},g' \
	    -e 's,@OTA_AUTO_POLL@,${OTA_AUTO_POLL},g' \
	    -e 's,@OTA_PREFER_STREAMING@,${OTA_PREFER_STREAMING},g' \
	    ${WORKDIR}/config.json.in > ${D}${sysconfdir}/ota-device/config.json
	chmod 0644 ${D}${sysconfdir}/ota-device/config.json
}

FILES:${PN} = "${sysconfdir}/ota-device/config.json"
