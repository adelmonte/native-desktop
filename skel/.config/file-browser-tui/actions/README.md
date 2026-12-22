# Context menu actions

Each *.toml file here adds actions to the right-click menu. Changes apply
the next time a menu opens.

    submenu = "Convert"        # optional: group under a submenu
    mime = ["video/*"]         # optional: image/*, inode/directory,
                               # all/allfiles (files only), all/all

    [[action]]
    label = "Convert to webm"
    icon = "video"             # optional freedesktop icon name
    command = "ffmpeg -i %f -y %f.webm"

Placeholders (paths are shell-quoted for you):
    %f  one file; the command runs once per selected file
    %F  all selected files; the command runs once
    %d  the directory containing the file
    %u / %U  same as %f / %F (KDE service menu compatibility)
    %%  a literal %; any other %x is left as is

Right-clicking the folder background targets the current folder
(mime inode/directory). Files imported from KDE service menus note their
source on the first line.
