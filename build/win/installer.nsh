!macro customInstall
  WriteRegStr HKCU "Software\Classes\Directory\Background\shell\Blackbox" "" "Open &Blackbox CLI here"
  WriteRegStr HKCU "Software\Classes\Directory\Background\shell\Blackbox" "Icon" `"$appExe"`
  WriteRegStr HKCU "Software\Classes\Directory\Background\shell\Blackbox\command" "" `"$appExe" "%V"`

  WriteRegStr HKCU "Software\Classes\Directory\shell\Blackbox" "" "Open &Blackbox CLI here"
  WriteRegStr HKCU "Software\Classes\Directory\shell\Blackbox" "Icon" `"$appExe"`
  WriteRegStr HKCU "Software\Classes\Directory\shell\Blackbox\command" "" `"$appExe" "%V"`

  WriteRegStr HKCU "Software\Classes\Drive\shell\Blackbox" "" "Open &Blackbox CLI here"
  WriteRegStr HKCU "Software\Classes\Drive\shell\Blackbox" "Icon" `"$appExe"`
  WriteRegStr HKCU "Software\Classes\Drive\shell\Blackbox\command" "" `"$appExe" "%V"`
!macroend

!macro customUnInstall
  DeleteRegKey HKCU "Software\Classes\Directory\Background\shell\Blackbox"
  DeleteRegKey HKCU "Software\Classes\Directory\shell\Blackbox"
  DeleteRegKey HKCU "Software\Classes\Drive\shell\Blackbox"
!macroend

!macro customInstallMode
  StrCpy $isForceCurrentInstall "1"
!macroend

!macro customInit
  IfFileExists $LOCALAPPDATA\Blackbox\Update.exe 0 +2
  nsExec::Exec '"$LOCALAPPDATA\Blackbox\Update.exe" --uninstall -s'
!macroend
