{ config, lib, pkgs, ... }:

# Audio configuration ported from ciri-mainline:
# https://github.com/mkopec/ciri-mainline

let
  ciriSpeakerCalibration = pkgs.writeShellScript "ciri-speaker-calibration" ''
    export PATH="${lib.makeBinPath (with pkgs; [
      alsa-utils
      coreutils
      kmod
    ])}:$PATH"
    ${builtins.readFile ./ciri-speaker-calibration}
  '';

  ciriAlsaUcm = pkgs.runCommand "ciri-alsa-ucm" {} ''
    install -Dm644 ${./ucm2/conf.d/sof-mt8188_m983/HiFi.conf} \
      $out/share/alsa/ucm2/conf.d/sof-mt8188_m983/HiFi.conf
    install -Dm644 ${./ucm2/conf.d/sof-mt8188_m983/sof-mt8188_m983.conf} \
      $out/share/alsa/ucm2/conf.d/sof-mt8188_m983/sof-mt8188_m983.conf
    install -Dm644 ${./ucm2/conf.d/sof-mt8188_m983/sof-mt8188_m98390_5682.conf} \
      $out/share/alsa/ucm2/conf.d/sof-mt8188_m983/sof-mt8188_m98390_5682.conf
  '';
in
{
  mobile.quirks.audio.alsa-ucm-meld = true;

  environment.systemPackages = [
    ciriAlsaUcm
  ];

  # The Pro Audio profile probes every AFE PCM, including DMAs owned by SOF
  # and front ends that cannot share SOF's nonatomic back ends, flooding
  # dmesg with ASoC -EINVAL errors. HiFi UCM is unaffected.
  environment.etc."wireplumber/wireplumber.conf.d/51-ciri-disable-pro-audio.conf".source =
    ./wireplumber/51-ciri-disable-pro-audio.conf;

  # Apply the MAX98390 speaker calibration from the RO VPD at boot, like
  # ChromeOS's sound_card_init.
  systemd.services.ciri-speaker-calibration = {
    description = "Apply the speaker amplifier calibration";
    wantedBy = [ "sound.target" ];
    wants = [ "sound.target" ];
    after = [ "alsa-restore.service" "alsa-state.service" "sound.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${ciriSpeakerCalibration}";
    };
  };
}
