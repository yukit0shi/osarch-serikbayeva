# Lab 9 — The help-system scavenger hunt

Name: Aisulu S.
Machine: Windows 11 guest VM (Build 10.0.26100.9974), PowerShell 7.6.11
Date: 27.12.2026

## What I did

Installed PowerShell 7.6.11 inside the Windows 11 guest VM, updated the local help database, recorded the whole session with `Start-Transcript`, answered Q1–Q15 using built-in help tools only, and repeated Q1–Q3 in `cmd.exe`:

```powershell
$PSVersionTable.PSVersion
Update-Help -UICulture en-US -ErrorAction SilentlyContinue
Get-Help Get-Process -Examples
Start-Transcript -Path "evidence\help-session.txt"
# ... Q1–Q15 commands ...
Stop-Transcript
```

In `cmd.exe`, saved the built-in help outputs to `evidence\cmd-equivalents.txt` using `help`, `net help stop`, `sc stop /?`, `echo n | sc /?`, and `dir /?`.

## Result

### Q1 — stop a service
**Answer:** `Stop-Service` with the `-Force` parameter (`SwitchParameter`). Help says: *"Forces the cmdlet to stop a service even if that service has dependent services."*
**Path:** `Get-Command -Verb Stop -Noun Service` → `Get-Help Stop-Service -Parameter Force`

### Q2 — list folder contents recursively
**Answer:** `Get-ChildItem` with the `-Recurse` parameter (`SwitchParameter`). Help says: *"Gets the items in the specified locations and in all child items of the locations."*
**Path:** `Get-Command -Noun ChildItem` → `Get-Help Get-ChildItem -Parameter Recurse`

### Q3 — show hidden files
**Answer:** Yes, there is more than one way:
- `-Force` — *"Allows the cmdlet to get items that otherwise can't be accessed by the user, such as hidden or system files."* (does not override security restrictions).
- `-Hidden` — FileSystem provider only; gets only hidden items.
- `-Attributes` — FileSystem provider only; filters items by attributes (mentioned in the `-Hidden` help text and confirmed separately with `-Path C:\`).
**Path:** `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Path C:\ -Parameter Hidden` → `Get-Help Get-ChildItem -Path C:\ -Parameter Attributes`

### Q4 — 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20` (confirmed running live; newest event captured started with `ProviderName: Microsoft-Windows-Kernel-Power`, `Id: 566`).
**Path:** `Get-Help Get-WinEvent -Parameter LogName` → `Get-Help Get-WinEvent -Parameter MaxEvents` → `Get-WinEvent -LogName System -MaxEvents 20`

### Q5 — wildcards on `Get-Process -Name`
**Answer:** Yes. The parameter metadata lists `globbing : true`, and the help line reads: *"Specifies one or more processes by process name. You can specify multiple process names separated by commas and use wildcard characters. Using the `-Name` parameter is optional."*
**Path:** `Get-Help Get-Process -Parameter Name`

### Q6 — `gci` and its other aliases
**Answer:** `gci` is an alias for `Get-ChildItem`. On this machine, the other aliases for `Get-ChildItem` are `dir` and `ls`.
**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — cmdlets whose noun is `Item`
**Answer:** **9** cmdlets (all from `Microsoft.PowerShell.Management`, v7.0.0.0): `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.
**Path:** `Get-Command -Noun Item` → `(Get-Command -Noun Item).Count` → `Get-Command -Noun Item -CommandType Cmdlet` (error)
**Note:** Adding `-CommandType Cmdlet` alongside `-Noun Item` failed with *"Parameter set cannot be resolved using the specified named parameters."*

### Q8 — `Create` vs `New`, and approved verbs command
**Answer:** Use `New` (not `Create`). `Get-Verb` shows the list of approved verbs.
**Path:** `Get-Command -Verb Create` (no matching commands) → `Get-Command -Verb New` (returned commands such as `New-AutologgerConfig`, `New-FileShare`, `New-NetFirewallHyperVRule`) → `Get-Command *verb*` → `Get-Verb`

### Q9 — process object memory properties
**Answer:** Twenty matching properties were listed on `System.Diagnostics.Process`, including `WorkingSet`, `WorkingSet64`, `PrivateMemorySize64`, `PagedMemorySize64`, `VirtualMemorySize64`, `PeakWorkingSet64`, and `NonpagedSystemMemorySize64` (plus `MaxWorkingSet`, `MinWorkingSet`, and `PagedSystemMemorySize`).
**Path:** `Get-Process | Get-Member -MemberType Property *mem*` → `Get-Process | Get-Member -MemberType Property *working*`

### Q10 — full type name returned by `Get-Service`
**Answer:** `System.Service.ServiceController#StartupType`
**Path:** `Get-Service | Get-Member | Out-String -Stream | Select-Object -First 6`

### Q11 — comparison operators `about_` topic and case-sensitive equality
**Answer:** Topic `about_Comparison_Operators` (`ABOUT_COMPARISON_OPERATORS`). The case-sensitive equality operator is `-ceq` (*"-eq, -ieq, -ceq - equals"*; *"-ceq is the case-sensitive version of -eq"*).
**Path:** `Get-Help about_Comparison*` → `Get-Help about_Comparison_Operators | Out-String -Stream | Select-String -Pattern "case-sensitive|ceq" -Context 0,2`

### Q12 — check whether a computer answers on TCP port 443
**Answer:** `Test-NetConnection` (reported as `CommandType: Function`), run as:
`Test-NetConnection -ComputerName example.com -Port 443`
Returned `RemoteAddress: 172.66.147.243` and `TcpTestSucceeded: True`.
**Path:** `Get-Command *connection*` → `Get-Help Test-NetConnection -Parameter Port` → `Get-Help Test-Connection -Parameter TcpPort` → `Test-NetConnection -ComputerName example.com -Port 443`

### Q13 — `-WhatIf` and its `about_` topic
**Answer:** `-WhatIf` *"Displays a message that describes the effect of the command, instead of executing the command."* (overrides `$WhatIfPreference`, which defaults to `0` / disabled). Explained once for all supporting commands in `about_CommonParameters` (`ABOUT_COMMONPARAMETERS`).
**Path:** `Get-Help about_Common*` → `Get-Help about_CommonParameters | Out-String -Stream | Select-String -Pattern "WhatIf" -Context 0,4`

### Q14 — write objects to CSV without overwriting
**Answer:** `Export-Csv` with the `-NoClobber` parameter. Help says: *"Use this parameter so that `Export-Csv` does not overwrite an existing file. By default, if the file exists in the specified path, `Export-Csv` overwrites the file without warning."*
**Path:** `Get-Command *csv*` → `Get-Help Export-Csv` → `Get-Help Export-Csv -Parameter NoClobber`
**Note:** Plain `Get-Help Export-Csv` only listed `[-NoClobber]` in the syntax block without explaining it; `-Parameter NoClobber` gave the actual description.

### Q15 — execution policy
**Answer:** Current execution policy on this machine: `RemoteSigned`. Cmdlet to change it: `Set-ExecutionPolicy` (module `Microsoft.PowerShell.Security`). Value for current user only: `-Scope CurrentUser` (*"`CurrentUser` - Affects only the current user"*).
**Path:** `Get-ExecutionPolicy` → `Get-Command *ExecutionPolicy*` → `Get-Help Set-ExecutionPolicy -Parameter Scope`

## CMD comparison (Q1, Q2, Q3)

- **Q1 — stop a service:**
  - **CMD command:** `NET STOP service` or `sc <server> stop [service name]`.
  - **Help read:** `help`, `net help stop`, `sc stop /?`, `echo n | sc /?`.
  - **What I could not find:** `NET` does not even appear in the `help` command list. `net help stop` notes that *"some services are dependent on others. Stopping one service can stop others."* but gives no force flag equivalent to `-Force`. `sc stop /?` failed completely with `[SC] OpenService FAILED 123`, and `sc /?` listed `stop` as a single line (`Sends a STOP request to a service`) with no force option documented (only a separate `EnumDepend` command).
- **Q2 — list folder contents recursively:**
  - **CMD command:** `DIR /S`
  - **Help read:** `dir /?` (`/S` — *"Displays files in specified directory and all subdirectories."*).
  - **What I could not find:** No runnable usage examples and no description of output structure or object properties (CMD returns plain text only).
- **Q3 — show hidden files:**
  - **CMD command:** `DIR /A:H`
  - **Help read:** `dir /?` (`/A` — *"Displays files with specified attributes"*, `H` — *Hidden files*, `-` prefix means not).
  - **What I could not find:** No separate switch comparable to PowerShell's `-Force` vs `-Hidden`, and no examples showing how to combine multiple attributes.

## Closing paragraph — which shell's help was harder

CMD's help system was significantly harder to use than PowerShell 7's. When I did not know a command's name, PowerShell's `Get-Command -Verb Stop -Noun Service` and `Get-Command *csv*` pointed directly to the right tool, whereas CMD's `help` list omitted `NET` completely even though `net help stop` exists, and `SC` only showed a one-line summary buried in an alphabetical list. PowerShell's help syntax was also consistent across every cmdlet I checked: even when plain `Get-Help Export-Csv` only showed `[-NoClobber]` in the syntax block, adding `-Parameter NoClobber` immediately returned the full explanation. In contrast, CMD tools did not agree on how to ask for help: `dir /?` printed a clean reference, `sc stop /?` treated `/?` as a service name and failed with `[SC] OpenService FAILED 123`, and `echo n | sc /?` began with `ERROR: Unrecognized command` while reporting a nonexistent pipe error. PowerShell also let me inspect what a command actually returns through `Get-Member`—showing `System.Service.ServiceController#StartupType` for `Get-Service` and 20 memory-related properties on `System.Diagnostics.Process`—while CMD outputs plain text with no built-in metadata. Finally, after `Update-Help`, PowerShell gave ten full examples for `Get-Process` and single conceptual pages like `about_Comparison_Operators` and `about_CommonParameters` for `-ceq` and `-WhatIf`, whereas `dir /?` and `net help stop` included zero usage examples.

## What did not work the first time

1. **Missing PowerShell 7 and `winget` in the VM:** Opening PowerShell initially launched Windows PowerShell 5.1 (Build `26100.9818`). Running `winget install --id Microsoft.PowerShell --source winget` and `pwsh --version` both failed with `CommandNotFoundException`, and `C:\Users\Aisulu\AppData\Local\Microsoft\WindowsApps\winget.exe` did not exist. Installed PowerShell 7.6.11 using the official MSI script (`iex "& { $(irm https://aka.ms/install-powershell.ps1) } -UseMSI"`), opened a new `pwsh` window, and confirmed `Major 7`.
2. **`Get-Command -Noun Item -CommandType Cmdlet` (Q7):** Failed with `Parameter set cannot be resolved using the specified named parameters.` because `-Noun` and `-CommandType` cannot be combined that way in `Get-Command`. Ran `Get-Command -Noun Item` and `(Get-Command -Noun Item).Count` instead, which returned all `9` cmdlets.
3. **`Get-Command -Verb Create` (Q8):** Returned no results because `Create` is not an approved PowerShell verb; moved on to `Get-Command -Verb New` and `Get-Verb`.
4. **`sc` help behavior in CMD (Q1):** `sc stop /?` interpreted `/?` as a service name and failed with `[SC] OpenService FAILED 123: The filename, directory name, or volume label syntax is incorrect.` Piping `echo n | sc /?` printed `The process tried to write to a nonexistent pipe.` and started the output with `ERROR: Unrecognized command` before showing the command list.

## Evidence

- [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt) — raw CMD help outputs for `help`, Q1 (`net help stop`, `sc stop /?`, `sc /?`), and Q2/Q3 (`dir /?`)
- [evidence/help-session.txt](evidence/help-session.txt) — full PowerShell 7.6.11 transcript recording every command path and output for Q1–Q15
