#===============================================================================
# REMOVABLE MEDIA — USB sticks, external HDD/SSD, SD/microSD, phones
#
# Shared stack imported by every host so removable storage is handled the
# same way everywhere:
#
#   kernel drivers -> udisks2 (D-Bus) -> polkit -> gvfs (Nemo/Nautilus)
#
# udisks2 is the service that actually probes and mounts the devices; gvfs
# makes them appear in the desktop file manager (Nemo or Nautilus).
#===============================================================================

{ pkgs, ... }:

{
  #=============================================================================
  # KERNEL DRIVERS
  #=============================================================================

  # Cargar explícitamente los drivers de almacenamiento evita depender del
  # autoload bajo demanda, que falla con lectores de tarjetas que aparecen
  # tarde en el arranque o que se re-enumeran al insertar la tarjeta.
  boot.kernelModules = [
    "usb_storage"    # pendrives, discos externos, lectores USB
    "uas"            # USB Attached SCSI (puentes USB 3.0)
    "sd_mod"         # capa de disco SCSI (sdX)
    "mmc_block"      # tarjetas SD/microSD (mmcblkX)
    "sdhci"          # controlador SD genérico
    "sdhci_pci"      # lectores SD por PCIe
    "rtsx_pci_sdmmc" # lectores Realtek PCIe (muchos laptops)
    "rtsx_usb_sdmmc" # lectores Realtek USB
    "exfat"          # las microSD/SDXC suelen venir formateadas en exFAT
    "ntfs3"          # NTFS (discos de Windows)
    "vfat"           # FAT16/FAT32
    "hfs"            # discos antiguos de macOS
    "hfsplus"        # discos HFS+ de macOS
    "isofs"          # ISO-9660 (CD/DVD y algunas imágenes)
    "udf"            # UDF (DVD/Blu-ray)
    "fuse"           # montajes en espacio de usuario (ntfs-3g, etc.)
  ];

  # Sistemas de archivos que udisks2 puede montar sin estar en /etc/fstab.
  boot.supportedFilesystems = [
    "exfat"
    "ntfs"
    "vfat"
    "ext4"
    "btrfs"
    "xfs"
    "f2fs"
    "hfs"
    "hfsplus"
    "udf"
    "iso9660"
  ];

  #=============================================================================
  # UDISKS2 + GVFS
  #=============================================================================

  # udisks2 expone los dispositivos por D-Bus y se encarga de montarlos.
  # gvfs es lo que hace que Nemo/Nautilus los muestre en la barra lateral.
  services.udisks2.enable = true;
  services.gvfs.enable = true;

  #=============================================================================
  # POLKIT
  #=============================================================================

  # Permite al grupo "users" montar, desmontar, expulsar y desbloquear
  # discos desde Nemo/Nautilus sin pedir contraseña. Formatear o
  # reparticionar sigue pidiendo autenticación de administrador.
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      var actions = [
        "org.freedesktop.udisks2.filesystem-mount",
        "org.freedesktop.udisks2.filesystem-mount-system",
        "org.freedesktop.udisks2.filesystem-mount-other-seat",
        "org.freedesktop.udisks2.filesystem-mount-other-user",
        "org.freedesktop.udisks2.filesystem-unmount-others",
        "org.freedesktop.udisks2.filesystem-fstab",
        "org.freedesktop.udisks2.eject-media",
        "org.freedesktop.udisks2.eject-media-other-seat",
        "org.freedesktop.udisks2.eject-media-system",
        "org.freedesktop.udisks2.power-off-drive",
        "org.freedesktop.udisks2.power-off-drive-other-seat",
        "org.freedesktop.udisks2.power-off-drive-system",
        "org.freedesktop.udisks2.encrypted-unlock",
        "org.freedesktop.udisks2.encrypted-unlock-other-seat",
        "org.freedesktop.udisks2.encrypted-lock-others",
        "org.freedesktop.udisks2.rescan"
      ];
      if (actions.indexOf(action.id) !== -1 && subject.isInGroup("users")) {
        return polkit.Result.YES;
      }
    });
  '';

  #=============================================================================
  # UDEV
  #=============================================================================

  services.udev.extraRules = ''
    # No suspender el puente de los dispositivos de almacenamiento USB: algunos
    # discos externos pierden el enlace y "desaparecen" al reactivarse.
    ACTION=="add", SUBSYSTEM=="usb", ATTRS{bInterfaceClass}=="08", \
      TEST=="power/control", ATTR{power/control}="on"
  '';

  #=============================================================================
  # USERSPACE TOOLS
  #=============================================================================

  environment.systemPackages = with pkgs; [
    udisks2
    gvfs
    lsof        # gvfs lo usa al desmontar; sin él registra errores
    usbutils    # lsusb, para diagnosticar dispositivos USB

    # fsck/mkfs de cada sistema de archivos que puede traer un dispositivo
    exfatprogs
    ntfs3g
    dosfstools
    e2fsprogs
    btrfs-progs
    xfsprogs
    f2fs-tools
    hfsprogs    # discos HFS+ de macOS
    udftools    # UDF/ISOs

    libmtp      # móviles Android por MTP (gvfs lo usa en Nemo/Nautilus)
  ];
}
