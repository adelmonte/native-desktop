function catvid --wraps mpv --description 'Play a video as text in the terminal (mpv)'; mpv --vo=tct --term-osd=force --really-quiet --profile=low-latency --scale=nearest $argv; end
