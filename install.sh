#!/bin/bash
set -e

echo "=== Installing base packages ==="
pacman -S --noconfirm networkmanager xorg-server xorg-xinit xorg-drivers \
  xfce4 xfce4-goodies xfce4-terminal xfce4-appfinder \
  lightdm lightdm-gtk-greeter \
  gnome-icon-theme tango-icon-theme clearlooks-phenix-theme \
  noto-fonts ttf-dejavu ttf-liberation \
  thunar thunar-volman gvfs usbutils pciutils ntfs-3g xfburn \
  mpv vlc moc moc-ffmpeg-plugin libdvdcss

echo "=== Enabling services ==="
systemctl enable NetworkManager
systemctl enable lightdm
systemctl enable bluetooth || true
systemctl enable cups || true
systemctl enable avahi-daemon || true
systemctl enable tlp || true
systemctl enable fstrim.timer || true
systemctl enable reflector.timer || true
systemctl enable pkgfile-update.timer || true

echo "=== Creating user ==="
if ! id onofreychuk &>/dev/null; then
  useradd -m -G wheel -s /bin/bash onofreychuk
fi
echo "Set password for user onofreychuk:"
passwd onofreychuk

echo "=== Writing LightDM config ==="
cat >/etc/lightdm/lightdm.conf <<'EOF'
[Seat:*]
greeter-session=lightdm-gtk-greeter
user-session=xfce
allow-guest=false
pam-service=lightdm
EOF

echo "=== Preparing XFCE config for user ==="
USER_HOME="/home/onofreychuk"
XFCE_CONF_DIR="$USER_HOME/.config/xfce4/xfconf/xfce-perchannel-xml"
mkdir -p "$XFCE_CONF_DIR"

cat >"$XFCE_CONF_DIR/xfce4-panel.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfce4-panel" version="1.0">
  <property name="panels" type="array">
    <value type="int" value="0"/>
  </property>
  <property name="panels/panel-0" type="empty">
    <property name="position" type="string" value="p=8;x=0;y=-1"/>
    <property name="length" type="uint" value="100"/>
    <property name="size" type="uint" value="32"/>
    <property name="plugin-ids" type="array">
      <value type="int" value="1"/>
      <value type="int" value="2"/>
      <value type="int" value="3"/>
      <value type="int" value="4"/>
      <value type="int" value="5"/>
    </property>
  </property>
  <property name="plugins/plugin-1" type="string" value="applicationsmenu"/>
  <property name="plugins/plugin-2" type="string" value="tasklist"/>
  <property name="plugins/plugin-3" type="string" value="separator"/>
  <property name="plugins/plugin-4" type="string" value="notification-plugin"/>
  <property name="plugins/plugin-5" type="string" value="clock"/>
</channel>
EOF

cat >"$XFCE_CONF_DIR/xfwm4.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xfwm4" version="1.0">
  <property name="general" type="empty">
    <property name="theme" type="string" value="Clearlooks-Phenix"/>
    <property name="title_alignment" type="string" value="center"/>
    <property name="button_layout" type="string" value="O|HMC"/>
    <property name="double_click_action" type="string" value="maximize"/>
    <property name="focus_new" type="bool" value="true"/>
    <property name="focus_hint" type="bool" value="true"/>
    <property name="cycle_hidden" type="bool" value="false"/>
  </property>
</channel>
EOF

cat >"$XFCE_CONF_DIR/xsettings.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="xsettings" version="1.0">
  <property name="Net" type="empty">
    <property name="ThemeName" type="string" value="Clearlooks-Phenix"/>
    <property name="IconThemeName" type="string" value="Tango"/>
    <property name="DoubleClickTime" type="int" value="400"/>
  </property>
  <property name="Xft" type="empty">
    <property name="DPI" type="int" value="96"/>
    <property name="HintStyle" type="string" value="hintslight"/>
    <property name="RGBA" type="string" value="rgb"/>
    <property name="Antialias" type="int" value="1"/>
  </property>
</channel>
EOF

cat >"$XFCE_CONF_DIR/keyboard-layout.xml" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<channel name="keyboard-layout" version="1.0">
  <property name="Default" type="empty">
    <property name="layouts" type="string" value="us,de,ru"/>
    <property name="variant" type="string" value=""/>
    <property name="options" type="string" value="grp:alt_shift_toggle"/>
  </property>
</channel>
EOF

echo "=== GTK config ==="
mkdir -p "$USER_HOME/.config/gtk-3.0"
cat >"$USER_HOME/.config/gtk-3.0/gtk.css" <<'EOF'
* {
  font-family: "DejaVu Sans", sans-serif;
  font-size: 10pt;
}
EOF

chown -R onofreychuk:wheel "$USER_HOME/.config"

echo "=== Enable sudo for wheel (manual step) ==="
echo "Run: EDITOR=nano visudo"
echo "Uncomment: %wheel ALL=(ALL:ALL) ALL"

echo "=== Done. Reboot after sudo is configured. ==="
