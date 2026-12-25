SUMMARY = "LubanCat RK3566 板级 ota-device-service 配置文件"
DESCRIPTION = "向镜像安装板级 /etc/ota-device/config.json（渠道地址、NBD 探测路径、\
五项升级后自检清单与重启前钩子），将板级策略与硬件无关的 ota-device-service 解耦。"

LICENSE = "MIT"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/MIT;md5=0835ade698e0bcf8506ecda2f7b4f302"

OTA_BASE_URL ??= "https://pub-b68514853b324ecaa66d426bae01a369.r2.dev"
OTA_CHANNEL ??= "stable-v2"
OTA_AUTO_POLL ??= "false"

SRC_URI = "file://config.json.in"

do_install[vardeps] += "OTA_BASE_URL OTA_CHANNEL OTA_AUTO_POLL"

do_install() {
	install -d ${D}${sysconfdir}/ota-device
	sed -e 's,@OTA_BASE_URL@,${OTA_BASE_URL},g' \
	    -e 's,@OTA_CHANNEL@,${OTA_CHANNEL},g' \
	    -e 's,@OTA_AUTO_POLL@,${OTA_AUTO_POLL},g' \
	    ${WORKDIR}/config.json.in > ${D}${sysconfdir}/ota-device/config.json
	chmod 0644 ${D}${sysconfdir}/ota-device/config.json
}

FILES:${PN} = "${sysconfdir}/ota-device/config.json"
