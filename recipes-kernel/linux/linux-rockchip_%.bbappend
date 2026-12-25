# BSP 层板级内核定制挂载点(priority 10)。
# 承载板级设备树(base.dtsi + 显示/云台变体)、按显示变体条件启用的 display.cfg，
# 以及 RK3566 内核所需的容器与 OTA NBD 片段(container.cfg / ota.cfg)。

FILESEXTRAPATHS:prepend := "${THISDIR}/files:"

SRC_URI:append:rk3566-lubancat = " \
    file://rk3566-lubancat-1io-base.dtsi \
    file://rk3566-lubancat-1io-mipi7.dtsi \
    file://rk3566-lubancat-1io-hdmi.dtsi \
    file://rk3566-lubancat-1io-headless.dtsi \
    file://rk3566-lubancat-1io-gimbal.dtsi \
    file://rk3566-lubancat-1io-headless.dts \
    file://rk3566-lubancat-1io-headless-gimbal.dts \
    file://rk3566-lubancat-1io-hdmi.dts \
    file://rk3566-lubancat-1io-hdmi-gimbal.dts \
    file://rk3566-lubancat-1io-mipi7.dts \
    file://rk3566-lubancat-1io-mipi7-gimbal.dts \
    file://container.cfg \
    file://ota.cfg \
    ${@'file://display.cfg' if d.getVar('LUBANCAT_HW_DISPLAY') == 'mipi7' else ''} \
"

# 放在 do_configure 之前:此时 ${S} 已解包好,而内核尚未开始配置/编译。
do_configure:prepend:rk3566-lubancat() {
	install -m 0644 ${WORKDIR}/rk3566-lubancat-1io-*.dtsi \
		${S}/arch/arm64/boot/dts/rockchip/
	install -m 0644 ${WORKDIR}/rk3566-lubancat-1io-*.dts \
		${S}/arch/arm64/boot/dts/rockchip/

	MK=${S}/arch/arm64/boot/dts/rockchip/Makefile
	for dtb in \
		rk3566-lubancat-1io-headless.dtb \
		rk3566-lubancat-1io-headless-gimbal.dtb \
		rk3566-lubancat-1io-hdmi.dtb \
		rk3566-lubancat-1io-hdmi-gimbal.dtb \
		rk3566-lubancat-1io-mipi7.dtb \
		rk3566-lubancat-1io-mipi7-gimbal.dtb
	do
		grep -qF "$dtb" "$MK" || \
			echo "dtb-\$(CONFIG_ARCH_ROCKCHIP) += $dtb" >> "$MK"
	done
}
