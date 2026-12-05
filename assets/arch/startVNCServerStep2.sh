#! /bin/bash

if [[ -z "${INITIAL_USERNAME}" ]]; then
  INITIAL_USERNAME="user"
fi

if [[ -z "${INITIAL_VNC_PASSWORD}" ]]; then
  INITIAL_VNC_PASSWORD="userland"
fi

if [ ! -f /home/$INITIAL_USERNAME/.vnc/passwd ]; then
  mkdir /home/$INITIAL_USERNAME/.vnc
  x11vnc -storepasswd $INITIAL_VNC_PASSWORD /home/$INITIAL_USERNAME/.vnc/passwd
fi

if [[ -z "${DIMENSIONS}" ]]; then
  DIMENSIONS="1024x768"
fi

if [[ -z "${VNC_DISPLAY}" ]]; then
  VNC_DISPLAY="51"
fi

rm /tmp/.X${VNC_DISPLAY}-lock
Xvfb :${VNC_DISPLAY} -screen 0 ${DIMENSIONS}x16 &
XVFB_PID=$!
export DISPLAY=:${VNC_DISPLAY}
cd ~

# Wait until the display answers before anything draws on it. A fixed two seconds was too short
# on a cold start (a cloud machine's one CPU): twm and xsetroot found no display and gave up,
# leaving a black desktop with no window manager.
for i in $(seq 1 30); do
  xsetroot -cursor_name left_ptr > /dev/null 2>&1 && break
  kill -0 $XVFB_PID 2>/dev/null || break
  sleep 1
done

xrdb -load $HOME/.Xresources
xsetroot -solid gray &
xterm -geometry 80x24+0+0 -e /bin/bash --login &
LANG=C twm &
# -forever: x11vnc otherwise exits when its first viewer disconnects, and the desktop can't be
# opened again while it keeps running (UserLAnd Cloud reconnects to the machine's desktop).
x11vnc -xkb -noxrecord -noxfixes -noxdamage -display :${VNC_DISPLAY} -N -usepw -shared -noshm -forever &
VNC_PID=$!
echo $VNC_PID > /home/$INITIAL_USERNAME/.vnc/localhost:${VNC_DISPLAY}.pid
