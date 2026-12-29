{
  mobile-nixos
, fetchurl
, python3
, ...
}:

mobile-nixos.kernel-builder {
  version = "7.3.11";
  configfile = ./config.aarch64;

  src = fetchurl {
    url = "https://mirror.nju.edu.cn/kernel.org/linux/kernel/v7.x/linux-7.3.11.tar.xz";
    hash = "sha256-gROyLUDzuXEoPhNOXGZrOtfzh02cHpu8A1bKP/bPxl4=";
  };

  patches = [
    # [PATCH] arm64: dts: mediatek: mt8188-geralt: enable touchpad
    (fetchurl {
      url = "https://lore.kernel.org/all/20260504072846.2581096-1-zhengxingda@iscas.ac.cn/raw";
      hash = "sha256-dgVOnNXBsMNOxlkiSImgrAGXw35kITN3nkM2QZSj5Ks=";
    })
    ./61d7026a950510f48b2a4a8fcdfd84ce38b85523.patch
    ./6cd6c4fb04d418fad4023bb69f023503ac239ba4.patch
    ./pcie_wifi_bt.diff
    ./0001-HID-Add-hid-himax-from-chromiumos-third_party-kernel.patch
    ./0001-HID-hid-himax-master-controller.patch
    ./0001-dts-mediatek-enable-ciri-touch-support.patch
    ./0001-mtk-mdp3-skip-mmsys-vpp-rsz-on-mt8188.patch
    ./0001-media-mediatek-decoder-av1-vsi-extension-mt8188-forc.patch
    ./0001-arm64-dts-mediatek-mt8188-power-allocator.patch
  ];
  nativeBuildInputs = [ python3 ];
  isModular = true;
  isCompressed = false;
}
