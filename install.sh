#!/bin/bash
# PS4 Kali screen fix: wake HDMI, stop blanking, keep it awake.
# Usage: curl -fsSL https://raw.githubusercontent.com/tmoath07-svg/ps4-kali-screen-fix/main/install.sh | bash
set -e

TARGET_USER="${SUDO_USER:-$USER}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
[ -z "$TARGET_HOME" ] && TARGET_HOME="$HOME"
export DISPLAY="${DISPLAY:-:0}"
[ -z "$XAUTHORITY" ] && [ -f "$TARGET_HOME/.Xauthority" ] && export XAUTHORITY="$TARGET_HOME/.Xauthority"

echo "Installing PS4 Kali screen fix for user: $TARGET_USER"

sudo tee /usr/local/bin/kali-display-fix.sh > /dev/null << 'EOF'
#!/bin/sh
# Keep the PS4 HDMI display awake at 1920x1080.
xset s off 2>/dev/null
xset -dpms 2>/dev/null
xset dpms 0 0 0 2>/dev/null
xset dpms force on 2>/dev/null
OUT=$(xrandr 2>/dev/null | awk "/ connected/{print \$1; exit}")
if [ -n "$OUT" ]; then
  xrandr --output "$OUT" --mode 1920x1080 --rate 60 --brightness 1.0 --gamma 1:1:1 2>/dev/null
  if [ "$UNDERSCAN" != "0" ]; then
    xrandr --output "$OUT" --set underscan on --set "underscan hborder" 48 --set "underscan vborder" 27 2>/dev/null
  fi
fi
exit 0
EOF
sudo chmod +x /usr/local/bin/kali-display-fix.sh

sudo tee /usr/local/bin/kali-display-keepawake.sh > /dev/null << 'EOF'
#!/bin/sh
# Re-assert display wakefulness (some apps re-enable DPMS blanking).
export DISPLAY=:0
[ -z "$XAUTHORITY" ] && [ -f "$HOME/.Xauthority" ] && export XAUTHORITY="$HOME/.Xauthority"
xset s off 2>/dev/null
xset dpms 0 0 0 2>/dev/null
xset -dpms 2>/dev/null
xset dpms force on 2>/dev/null
exit 0
EOF
sudo chmod +x /usr/local/bin/kali-display-keepawake.sh

# Run the fix at every LightDM start (does not change login/autologin settings).
sudo mkdir -p /etc/lightdm/lightdm.conf.d
printf '[Seat:*]\ndisplay-setup-script=/usr/local/bin/kali-display-fix.sh\n' | sudo tee /etc/lightdm/lightdm.conf.d/51-display-fix.conf > /dev/null

# XFCE: run at login + disable blanking in settings.
mkdir -p "$TARGET_HOME/.config/autostart" "$TARGET_HOME/.config/systemd/user"
cat > "$TARGET_HOME/.config/autostart/kali-display-fix.desktop" << 'EOF'
[Desktop Entry]
Type=Application
Name=Kali Display Fix
Comment=Keep HDMI awake at 1920x1080
Exec=/usr/local/bin/kali-display-fix.sh
Terminal=false
X-GNOME-Autostart-enabled=true
OnlyShowIn=XFCE;
EOF

cat > "$TARGET_HOME/.config/systemd/user/kali-display-keepawake.service" << 'EOF'
[Unit]
Description=Keep PS4 HDMI screen awake
[Service]
Type=oneshot
ExecStart=/usr/local/bin/kali-display-keepawake.sh
EOF
cat > "$TARGET_HOME/.config/systemd/user/kali-display-keepawake.timer" << 'EOF'
[Unit]
Description=Re-assert display wakefulness every 4 minutes
[Timer]
OnBootSec=1min
OnActiveSec=4min
OnUnitActiveSec=4min
Unit=kali-display-keepawake.service
[Install]
WantedBy=timers.target
EOF

if command -v xfconf-query > /dev/null 2>&1; then
  xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/dpms-enabled -n -t bool -s false 2>/dev/null || true
  xfconf-query -c xfce4-power-manager -p /xfce4-power-manager/blank-on-ac -n -t int -s 0 2>/dev/null || true
  xfconf-query -c xfce4-screensaver -p /saver/enabled -n -t bool -s false 2>/dev/null || true
fi

systemctl --user daemon-reload 2>/dev/null || true
systemctl --user enable --now kali-display-keepawake.timer 2>/dev/null || true

# Wake the screen right now: renegotiate HDMI once, then apply the fix.
OUT=$(xrandr 2>/dev/null | awk '/ connected/{print $1; exit}')
if [ -n "$OUT" ]; then
  xrandr --output "$OUT" --off 2>/dev/null || true
  sleep 3
fi
/usr/local/bin/kali-display-fix.sh || true

echo "Done. Screen should be on at 1920x1080 and will not blank automatically."
echo "If edges are cropped differently on your TV, re-run with UNDERSCAN=0 to skip underscan."
