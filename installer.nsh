; 本次安装器持有的旧书库备份；空串表示无需备份/恢复（卸载器不用这个变量）。
!ifndef BUILD_UNINSTALLER
  Var NSMUpgradeBackupDir
!else
  ; LogicLib 的 ${if}/${isUpdated} 会占用 $R9 等寄存器，卸载器改用独立变量保存状态。
  Var NSMUninstallKeep
  Var NSMUninstallKeepDir
  Var NSMUninstallKeepCounter
!endif

; initMultiUser 已先从旧安装注册表或 /D 参数得到 $INSTDIR；不要无条件覆盖它。
; 仅当它正好是未定制时算出的默认英文目录，才换成原来的默认中文目录。
; 这样：全新安装保持旧体验；自定义目录升级原地覆盖；测试用 /D 也能隔离。
!macro customInit
  StrCpy $R0 "$LOCALAPPDATA\Programs\${APP_FILENAME}"
  ${if} $INSTDIR == $R0
    StrCpy $INSTDIR "$LOCALAPPDATA\Programs\小说设定管理器"
  ${endif}

  StrCpy $NSMUpgradeBackupDir ""
  ; 旧版卸载器的升级流程会清理整个安装目录，所以新安装器在调用它之前先复制一份书库。
  ; 备份放在同级目录：不随 $INSTDIR 被删；用复制而非移动，用户取消安装时原数据仍在。
  IfFileExists "$INSTDIR\小说库\*.*" 0 nsmNoInstalledLibrary
    StrCpy $NSMUpgradeBackupDir "$INSTDIR.nsm_upgrade_backup"
    IfFileExists "$NSMUpgradeBackupDir\*.*" 0 nsmMakeBackup
      RMDir /r "$NSMUpgradeBackupDir"   ; 原书库尚在，上次留下的备份只是冗余
    nsmMakeBackup:
    CreateDirectory "$NSMUpgradeBackupDir"
    ClearErrors
    CopyFiles /SILENT "$INSTDIR\小说库\*.*" "$NSMUpgradeBackupDir"
    IfErrors nsmBackupFailed
    Goto nsmBackupReady

  nsmNoInstalledLibrary:
    ; 上次升级在恢复前中断：原书库不在时，保留同级备份供后面恢复，不能再复制覆盖它。
    IfFileExists "$INSTDIR.nsm_upgrade_backup\*.*" 0 nsmBackupReady
      StrCpy $NSMUpgradeBackupDir "$INSTDIR.nsm_upgrade_backup"
    Goto nsmBackupReady

  nsmBackupFailed:
    RMDir /r "$NSMUpgradeBackupDir"
    StrCpy $NSMUpgradeBackupDir ""
    MessageBox MB_OK|MB_ICONSTOP "升级前备份「小说库」失败，已取消安装。原数据没有被改动。" /SD IDOK
    Abort
  nsmBackupReady:
!macroend

; 新程序文件写入后：若旧卸载器删掉了原书库，就把刚才的完整备份放回原位置。
!macro customInstall
  ${if} $NSMUpgradeBackupDir != ""
    IfFileExists "$INSTDIR\小说库\*.*" nsmLibrarySurvived
      ClearErrors
      Rename "$NSMUpgradeBackupDir" "$INSTDIR\小说库"
      IfErrors nsmRestoreByCopy
      StrCpy $NSMUpgradeBackupDir ""
      Goto nsmInstallRestoreDone

    nsmRestoreByCopy:
      CreateDirectory "$INSTDIR\小说库"
      ClearErrors
      CopyFiles /SILENT "$NSMUpgradeBackupDir\*.*" "$INSTDIR\小说库"
      IfErrors nsmRestoreFailed
      RMDir /r "$NSMUpgradeBackupDir"
      StrCpy $NSMUpgradeBackupDir ""
      Goto nsmInstallRestoreDone

    nsmLibrarySurvived:
      ; 新卸载器已经原地保留了书库（或本次不是升级）；同级副本是冗余的。
      RMDir /r "$NSMUpgradeBackupDir"
      StrCpy $NSMUpgradeBackupDir ""
      Goto nsmInstallRestoreDone

    nsmRestoreFailed:
      MessageBox MB_OK|MB_ICONSTOP "升级完成，但自动放回「小说库」失败。数据仍完整保存在：$NSMUpgradeBackupDir。请先不要打开软件，手工把这个文件夹改名为安装目录下的「小说库」。" /SD IDOK
  nsmInstallRestoreDone:
  ${endif}
!macroend

; 新卸载器：先决定是否保留书库，再删程序文件。自定义此阶段是为了不再等文件删完才询问。
!macro customRemoveFiles
  StrCpy $NSMUninstallKeepDir ""
  ${if} ${isUpdated}
    ; 新安装器在 customInit 已把书库完整备份到同级目录；这里可清空旧程序，装完由它恢复。
    Goto nsmUninstallRemoveProgram
  ${elseIf} ${Silent}
    StrCpy $NSMUninstallKeep "1"   ; 静默卸载也先保住数据，避免没有机会回答询问时误删
  ${else}
    StrCpy $NSMUninstallKeep ""
    MessageBox MB_YESNO|MB_ICONQUESTION "是否保留「小说库」数据？$\r$\n选择「是」= 保留小说库数据；选择「否」= 连同数据一起彻底删除" IDNO nsmUninstallDeleteData
    StrCpy $NSMUninstallKeep "1"
    Goto nsmUninstallKeepChoice
    nsmUninstallDeleteData:
    StrCpy $NSMUninstallKeep ""
    nsmUninstallKeepChoice:
  ${endif}

  ${if} $NSMUninstallKeep == "1"
    IfFileExists "$INSTDIR\小说库\*.*" 0 nsmUninstallRemoveProgram
      ; 手动卸载选择保留：复制到同级暂存处，清完程序文件再复制回原位。
      StrCpy $NSMUninstallKeepDir "$INSTDIR.nsm_keep"
      StrCpy $NSMUninstallKeepCounter 1
      nsmFindKeepPath:
      IfFileExists "$NSMUninstallKeepDir\*.*" 0 nsmKeepPathReady
        StrCpy $NSMUninstallKeepDir "$INSTDIR.nsm_keep_$NSMUninstallKeepCounter"
        IntOp $NSMUninstallKeepCounter $NSMUninstallKeepCounter + 1
        Goto nsmFindKeepPath
      nsmKeepPathReady:
      CreateDirectory "$NSMUninstallKeepDir"
      ClearErrors
      CopyFiles /SILENT "$INSTDIR\小说库\*.*" "$NSMUninstallKeepDir"
      IfErrors nsmKeepFailed
  ${endif}

  nsmUninstallRemoveProgram:
  RMDir /r "$INSTDIR"
  ${if} $NSMUninstallKeepDir != ""
    CreateDirectory "$INSTDIR\小说库"
    ClearErrors
    CopyFiles /SILENT "$NSMUninstallKeepDir\*.*" "$INSTDIR\小说库"
    IfErrors nsmKeepRestoreFailed
    RMDir /r "$NSMUninstallKeepDir"
  ${endif}
  Goto nsmUninstallFilesDone

  nsmKeepFailed:
    RMDir /r "$NSMUninstallKeepDir"
    StrCpy $NSMUninstallKeepDir ""
    MessageBox MB_OK|MB_ICONSTOP "无法保护「小说库」，已取消卸载。请关闭占用文件的程序后重试。"
    Abort
  nsmKeepRestoreFailed:
    MessageBox MB_OK|MB_ICONSTOP "程序已卸载，但「小说库」未能放回原处。数据仍完整保存在：$NSMUninstallKeepDir。请手工把它移到别处保留。"
  nsmUninstallFilesDone:
!macroend
