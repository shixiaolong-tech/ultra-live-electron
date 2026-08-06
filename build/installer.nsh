# Custom NSIS include script.
#
# electron-builder auto-detects this file as `<buildResources>/installer.nsh`
# (see app-builder-lib/out/targets/nsis/NsisTarget.js -> getResource(include, "installer.nsh")),
# so no `nsis.include` entry is needed in electron-builder.json5.
#
# WHY THIS EXISTS
# ---------------
# `win.icon` is deliberately NOT set, so rcedit never writes an icon resource
# into the application exe. Embedding an icon changes the exe's bytes, and on at
# least one Windows 10 machine that reproducibly caused the TRTC native capture
# layer to deliver black camera frames (security / camera-privacy software that
# keys its "allowed" record on the executable's content is the prime suspect).
#
# Without `win.icon` the exe keeps Electron's default icon, so the shortcuts
# would show the Electron logo. This script fixes that by shipping a standalone
# .ico and pointing the shortcuts at it — the exe itself is left untouched.
#
# The window / taskbar icon of the *running* app is a separate thing and is set
# via `BrowserWindow({ icon })` in TUILiveKit.main.js.

!macro customInstall
  # `customInstall` is inserted AFTER addStartMenuLink / addDesktopLink
  # (app-builder-lib/templates/nsis/installSection.nsh), so the shortcuts already
  # exist at this point and we only rewrite them with an explicit icon file.

  SetOutPath $INSTDIR
  File "/oname=app.ico" "${PROJECT_DIR}\public\icon2.ico"

  ${if} ${FileExists} "$INSTDIR\app.ico"
    # Only rewrite links that already exist. This respects both the user's
    # "do not create a desktop shortcut" choice and electron-builder's
    # keepShortcuts upgrade path.
    ${if} ${FileExists} "$newDesktopLink"
      CreateShortCut "$newDesktopLink" "$appExe" "" "$INSTDIR\app.ico" 0 "" "" "${APP_DESCRIPTION}"
      # CreateShortCut sets the error flag when the target already existed.
      ClearErrors
      WinShell::SetLnkAUMI "$newDesktopLink" "${APP_ID}"
    ${endIf}

    ${if} ${FileExists} "$newStartMenuLink"
      CreateShortCut "$newStartMenuLink" "$appExe" "" "$INSTDIR\app.ico" 0 "" "" "${APP_DESCRIPTION}"
      ClearErrors
      WinShell::SetLnkAUMI "$newStartMenuLink" "${APP_ID}"
    ${endIf}

    # Icon shown in Settings -> Apps & features / Control Panel.
    WriteRegStr SHELL_CONTEXT "${UNINSTALL_REGISTRY_KEY}" "DisplayIcon" "$INSTDIR\app.ico,0"

    # SHCNE_ASSOCCHANGED -ask the shell to drop cached icons for the rewritten
    # shortcuts instead of keeping the previous (Electron default) bitmap.
    System::Call 'Shell32::SHChangeNotify(i 0x8000000, i 0, i 0, i 0)'
  ${endIf}
!macroend
