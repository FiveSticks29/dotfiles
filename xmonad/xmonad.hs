import XMonad
import XMonad.Util.EZConfig (additionalKeysP)
import XMonad.Util.SpawnOnce (spawnOnce)

import XMonad.Layout.Spacing
import XMonad.Layout.ThreeColumns
import XMonad.Layout.NoBorders

import XMonad.Hooks.EwmhDesktops
import XMonad.Hooks.ManageDocks

-- start of CONFIGGGGG

-- Palette pulled from the wallpaper (storm grey + magenta/coral foliage)
colBg, colMuted, colSnow, colMagenta, colCoral :: String
colBg      = "#1c1a21"  -- storm cloud dark
colMuted   = "#4a4553"  -- slate, for unfocused borders
colSnow    = "#c9c9d5"  -- snow / fog
colMagenta = "#d6246e"  -- foliage magenta (focused border)
colCoral   = "#f08a5d"  -- foliage orange

myLayout = spacingWithEdge 8 $ tiled ||| Mirror tiled ||| Full
  where
    tiled = Tall 1 (3/100) (1/2)

myWorkspaces :: [String]
myWorkspaces = ["Main", "Music", "Pristeam", "4", "5", "6", "Projects", "Background", "9"]

myManageHook :: ManageHook
myManageHook = composeAll
    [ className =? "firefox" --> doShift "Main"
    , className =? "amberol" --> doShift "Music"
    , className =? "steam"   --> doShift "Pristeam"
    , className =? "mpv"     --> doFloat
    , className =? "Gimp"    --> doFloat
    , resource  =? "desktop_window" --> doIgnore
    ]

myStartupHook :: X ()
myStartupHook = do
    spawnOnce "/home/fivesticks/screen.sh"
    spawn     "~/.config/polybar/launch.sh"
    spawnOnce "feh --bg-fill ~/Pictures/wallpapers/WALLPAPERS-ARE-OP.jpeg"  -- change to your real path
    spawnOnce "picom"   -- rounded corners live in ~/.config/picom/picom.conf
    spawnOnce "xsetroot -cursor_name left_ptr"
    spawnOnce "sunshine"

main :: IO ()
main = xmonad . ewmhFullscreen . ewmh . docks $ def
    { terminal           = "kitty"
    , modMask            = mod4Mask
    , focusFollowsMouse  = True
    , clickJustFocuses   = False  -- clicking a window focuses it AND passes the click through
    , layoutHook         = avoidStruts myLayout
    , manageHook         = myManageHook <+> manageHook def
    , startupHook        = myStartupHook
    , workspaces         = myWorkspaces
    , borderWidth        = 4
    , normalBorderColor  = colMuted
    , focusedBorderColor = colMagenta
    } `additionalKeysP`
    [ ("M-<Return>", spawn "kitty")
    , ("M-b",        spawn "firefox")
    , ("M-e",        spawn "dolphin")
    , ("M-p",        spawn "rofi -show drun")
    , ("<Print>", spawn "flameshot gui")
    ]
