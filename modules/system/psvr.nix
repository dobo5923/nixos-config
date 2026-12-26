{ config, lib, pkgs, ... }:

let
  # Патченый EDID для PSVR (сброшены YCbCr-флаги, чтобы amdgpu выводил RGB).
  # Файл создаётся командой `psvr-edid-fix` после подключения шлема к ПК.
  edidFile = ./psvr/psvr-edid.bin;
  hasEdid = builtins.pathExists edidFile;

  # Выход, к которому подключён блок обработки PSVR на этом ноутбуке.
  # Шлем определяется как SNY "SIE  HMD *08", в системе висит на DP-1.
  psvrOutput = "DP-1";

  # VR-плеер для 360°/180°/3D-видео (OpenXR + libmpv). В nixpkgs его нет,
  # собираем из исходников. yt-dlp в PATH нужен для YouTube-ссылок.
  tuxvrdome = pkgs.stdenv.mkDerivation rec {
    pname = "tuxvrdome";
    version = "1.0.0";
    src = pkgs.fetchFromGitHub {
      owner = "tzyvkq9eoyrg";
      repo = "tuxVRdome";
      rev = "4c14ef86e88ca7132998dd35d13aed8e29429204";
      hash = "sha256-gOpjOzeFv0Z8nTwaeH4+yFqC/mX6hjzZyIes2qHXngQ=";
    };
    nativeBuildInputs = with pkgs; [ cmake pkg-config makeWrapper ];
    buildInputs = with pkgs; [
      openxr-loader
      mpv
      glfw
      pango
      cairo
      gdk-pixbuf
      curl
      nlohmann_json
      glib
      ffmpeg
      vulkan-loader
      vulkan-headers
      libGL
      libX11
      libXrandr
      libXi
      libXcursor
      libXinerama
      libxkbcommon
      wayland
    ];
    postInstall = ''
      wrapProgram $out/bin/tuxvrdome --prefix PATH : ${lib.makeBinPath [ pkgs.yt-dlp ]}
    '';
    meta = {
      description = "Small VR video player for Linux (OpenXR + libmpv): flat, 180/360, photos and YouTube";
      homepage = "https://github.com/tzyvkq9eoyrg/tuxVRdome";
      license = lib.licenses.gpl3Only;
      mainProgram = "tuxvrdome";
    };
  };
in
{
  # --- Доступ к устройствам ---
  # /dev/uinput нужен WayVR для эмуляции мыши/клавиатуры в виртуальном столе.
  hardware.uinput.enable = true;

  # udev-правила xr-hardware (подключаются модулем services.monado) уже дают
  # пользователю доступ к HID-интерфейсам PSVR 054c:09af через тег uaccess.
  # Группы нужны WayVR: input — чтение физических устройств ввода,
  # uinput — запись в /dev/uinput.
  users.users.dobo.extraGroups = [ "input" "uinput" ];

  # --- Monado: OpenXR-рантайм с нативным драйвером PSVR ---
  services.monado = {
    enable = true;
    defaultRuntime = true;      # /etc/xdg/openxr/1/active_runtime.json
    forceDefaultRuntime = true; # ~/.config/openxr/1/active_runtime.json

    # В оконном режиме (X11/Wayland) Monado делит preferred-размер HMD пополам
    # (960x540) и рисует в маленький буфер, который композитор потом растягивает
    # на 1920x1080. Для PSVR убираем это деление: Wayland-окно сразу 1920x1080,
    # картинка в шлеме без апскейла.
    package = pkgs.monado.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/xrt/compositor/main/comp_settings.c \
          --replace-fail 's->preferred.width /= 2;' '/* psvr: keep full target width */' \
          --replace-fail 's->preferred.height /= 2;' '/* psvr: keep full target height */'
      '';
    });
  };

  # driftwm (Smithay) не отдаёт DRM-lease (wp_drm_lease_v1), поэтому direct-режим
  # Monado недоступен. Рендерим в полноэкранное Wayland-окно; правило driftwm
  # (modules/home/driftwm.nix) кладёт окно с app_id `openxr` на выход PSVR.
  systemd.user.services.monado.environment = {
    XRT_COMPOSITOR_FORCE_WAYLAND = "1";
    XRT_COMPOSITOR_XCB_FULLSCREEN = "1";
    # Встроенной Vega (Ryzen 3 5400U) тяжело с суперсэмплингом по умолчанию (140%):
    # рендерим 1:1 с панелью PSVR.
    XRT_COMPOSITOR_SCALE_PERCENTAGE = "100";
  };

  environment.systemPackages = [
    pkgs.openxr-loader
    pkgs.wayvr
    pkgs.xrgears
    tuxvrdome
  ];

  # --- EDID-оверрайд для AMD ---
  # Пока файла нет, секция выключена и используется штатный EDID шлема.
  hardware.display.edid.packages = lib.optionals hasEdid [
    (pkgs.runCommand "psvr-edid" { } ''
      mkdir -p "$out/lib/firmware/edid"
      cp ${edidFile} "$out/lib/firmware/edid/psvr.bin"
    '')
  ];
  hardware.display.outputs = lib.optionalAttrs hasEdid {
    ${psvrOutput}.edid = "psvr.bin";
  };
}
