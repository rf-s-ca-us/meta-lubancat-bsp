SUMMARY = "RK3566 二轴硬件 PWM 云台字符设备驱动 (/dev/gimbal)"
DESCRIPTION = "树外 platform+misc 内核模块，消费设备树绑定的两路硬件 PWM \
(pan=PWM12_M1, tilt=PWM13_M1)，在内核态集中做 50Hz 脉宽换算与机械限位保护。\
源码已外置至公开仓 rk3566-apps/drivers/gimbal-pwm，本配方按固定 SRCREV 拉取编译，\
且默认不强制 autoload（由 lubancat-gimbal-autoload 按需启用）。"

LICENSE = "GPL-2.0-only"
LIC_FILES_CHKSUM = "file://${COMMON_LICENSE_DIR}/GPL-2.0-only;md5=801f80980d171dd6425610833a22dbe6"

SRC_URI = "git://github.com/rf-s-ca-us/rk3566-apps.git;protocol=https;branch=main"
SRCREV = "2fd226f38006e402506b3687a25d45f06f067f57"

S = "${WORKDIR}/git/drivers/gimbal-pwm"

COMPATIBLE_MACHINE = "rk3566-lubancat"

inherit module

do_install() {
    install -d ${D}${nonarch_base_libdir}/modules/${KERNEL_VERSION}/extra
    install -m 0644 ${B}/gimbal_pwm.ko \
        ${D}${nonarch_base_libdir}/modules/${KERNEL_VERSION}/extra/
}

RPROVIDES:${PN} += "kernel-module-gimbal-pwm"
