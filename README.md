# meta-lubancat-bsp

独立的 Yocto **scarthgap**（5.0 LTS）硬件 BSP Layer，面向野火 LubanCat1-BTB（RK3566）开发板，与 OS 构建集成仓 [`yocto-build`](https://github.com/rf-s-ca-us/yocto-build) 及硬件无关板端 OTA 服务 [`ota-device-service`](https://github.com/rf-s-ca-us/ota-device-service) 解耦。

## 依赖

`LAYERDEPENDS_lubancat-bsp = "core rockchip"`

## 内容

- `conf/machine/rk3566-lubancat.conf`：机器配置、显示/云台 DTB 变体、`IMAGE_CLASSES += "rockchip-image lubancat-ab-image"` 与板级必装包
- `classes/lubancat-ab-image.bbclass`：6 分区真 A/B rootfs 槽位容量上限硬门禁与镜像后处理
- `wic/lubancat-ab.wks.in`：6 分区真 A/B 分区布局（`uboot` + `boot_a/b` + `rootfs_a/b` + `data`）
- `recipes-bsp/u-boot/`：U-Boot A/B 槽位切换、MMC env 与 `bootcount` 兜底补丁
- `recipes-bsp/fw-env/`：`/etc/fw_env.config`
- `recipes-core/rauc-conf/`：`/etc/rauc/system.conf`（`compatible=lubancat-rk3566-v2`）、`/etc/rauc/keyring.pem`、`rauc.service.d/10-lubancat-data.conf`
- `recipes-core/ota-config/`：板级 `/etc/ota-device/config.json`（渠道 URL、NBD 探针、5 项自检规则）
- `recipes-kernel/`：模块化 DTS/DTSI、`container.cfg` / `ota.cfg` / `display.cfg`、`rtl8821cu`、`gimbal-pwm`（源码外置 `rk3566-apps`）

## Maintainer & Patches

- Maintainer: rf-s-ca <300875045+rf-s-ca@users.noreply.github.com>
- Patches: Submit pull requests or patches via https://github.com/rf-s-ca-us/meta-lubancat-bsp
