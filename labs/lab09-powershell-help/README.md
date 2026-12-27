# Lab 9 — The help-system scavenger hunt

Driver first half: Serikbayeva
Machine: Maibenben X16C DESKTOP-PN2SJNK — Windows 11 guest VM (NT 10.0.26100.0), PowerShell 7.6.11
Date: 27.12.2026

## What I did

Installed PowerShell 7.6.11 inside the Windows 11 guest VM, updated local help, recorded the session with `Start-Transcript`, answered Q1–Q15 using built-in PowerShell help tools, and repeated Q1–Q3 in `cmd.exe`:

```powershell
$PSVersionTable.PSVersion
Update-Help -UICulture en-US -ErrorAction SilentlyContinue
Get-Help Get-Process -Examples
Start-Transcript -Path "evidence\help-session.txt"
# ... Q1–Q15 commands ...
Stop-Transcript
```

After closing the transcript, ran two quick follow-up checks to verify the raw .NET type name for Q10 (`(Get-Service | Select-Object -First 1).GetType().FullName`) and the cmdlet test for Q12 (`Test-Connection -TargetName example.com -TcpPort 443`).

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
- `-Attributes` — FileSystem provider only; gets files and folders matching specified attributes (referenced in the `-Hidden` help text and confirmed with `-Path C:\`).
**Path:** `Get-Help Get-ChildItem -Parameter Force` → `Get-Help Get-ChildItem -Path C:\ -Parameter Hidden` → `Get-Help Get-ChildItem -Path C:\ -Parameter Attributes`

### Q4 — 20 newest events from the System log
**Answer:** `Get-WinEvent -LogName System -MaxEvents 20` (ran live; returned 20 events, newest entry at `12/27/2026 8:15:10 AM`, `ProviderName: Microsoft-Windows-Kernel-Power`, `Id: 566`).
**Path:** `Get-Help Get-WinEvent -Parameter LogName` → `Get-Help Get-WinEvent -Parameter MaxEvents` → `Get-WinEvent -LogName System -MaxEvents 20`

### Q5 — wildcards on `Get-Process -Name`
**Answer:** Yes. Metadata reports `globbing : true`, and the help line reads: *"Specifies one or more processes by process name. You can specify multiple process names separated by commas and use wildcard characters. Using the `-Name` parameter is optional."*
**Path:** `Get-Help Get-Process -Parameter Name`

### Q6 — `gci` and its other aliases
**Answer:** `gci` is an alias for `Get-ChildItem`. The other aliases for `Get-ChildItem` on this machine are `dir` and `ls`.
**Path:** `Get-Alias gci` → `Get-Alias -Definition Get-ChildItem`

### Q7 — cmdlets whose noun is `Item`
**Answer:** **9** cmdlets (all in `Microsoft.PowerShell.Management`, v7.0.0.0): `Clear-Item`, `Copy-Item`, `Get-Item`, `Invoke-Item`, `Move-Item`, `New-Item`, `Remove-Item`, `Rename-Item`, `Set-Item`.
**Path:** `Get-Command -Noun Item` → `(Get-Command -Noun Item).Count` → `Get-Command -Noun Item -CommandType Cmdlet` (error)
**Note:** Combining `-Noun Item` with `-CommandType Cmdlet` failed with *"Parameter set cannot be resolved using the specified named parameters."*

### Q8 — `Create` vs `New`, and approved verbs command
**Answer:** Use `New` (not `Create`). `Get-Verb` shows the list of approved verbs and lists `New` (`Group: Common`, *"Creates a resource"*) with no `Create`. `Get-Command -Verb New` also included `New-LocalUser`.
**Path:** `Get-Command -Verb Create` (empty) → `Get-Command -Verb New` → `Get-Command *verb*` → `Get-Verb`

### Q9 — process object memory properties
**Answer:** 20 matching properties appeared on `System.Diagnostics.Process`, including `WorkingSet`, `WorkingSet64`, `PrivateMemorySize64`, `PagedMemorySize64`, `VirtualMemorySize64`, `PeakWorkingSet64`, and `NonpagedSystemMemorySize64`.
**Path:** `Get-Process | Get-Member -MemberType Property *mem*` → `Get-Process | Get-Member -MemberType Property *working*`

### Q10 — full type name returned by `Get-Service`
**Answer:** `System.ServiceProcess.ServiceController`
**Path:** `Get-Service | Get-Member | Out-String -Stream | Select-Object -First 6` → `(Get-Service | Select-Object -First 1).GetType().FullName`
**Note:** In `help-session.txt`, `Get-Member` displayed the adapted `TypeName:` line `System.Service.ServiceController#StartupType`. The follow-up `.GetType().FullName` call run right after `Stop-Transcript` confirmed the underlying .NET type `System.ServiceProcess.ServiceController`.

### Q11 — comparison operators `about_` topic and case-sensitive equality
**Answer:** Topic `about_Comparison_Operators` (`ABOUT_COMPARISON_OPERATORS`). The case-sensitive equality operator is `-ceq` (*"-eq, -ieq, -ceq - equals"*; *"-ceq is the case-sensitive version of -eq"*).
**Path:** `Get-Help about_Comparison*` → `Get-Help about_Comparison_Operators | Out-String -Stream | Select-String -Pattern "case-sensitive|ceq" -Context 0,2`

### Q12 — check whether a computer answers on TCP port 443
**Answer:** Cmdlet `Test-Connection` (`CommandType: Cmdlet`, module `Microsoft.PowerShell.Management`), using:
`Test-Connection -TargetName example.com -TcpPort 443`
Returned `True` (matching `-TcpPort` help: returns `$true` if a TCP connection is made and `$false` otherwise).
**Path:** `Get-Command *connection*` → `Get-Help Test-Connection -Parameter TcpPort` → `Test-Connection -TargetName example.com -TcpPort 443`
**Note:** `Test-Connection -TargetName example.com -TcpPort 443` was executed as a follow-up check right after `Stop-Transcript` and returned `True`. Inside the transcript, `Get-Command *connection*` also found `Test-NetConnection` (`CommandType: Function`, not a cmdlet), and running `Test-NetConnection -ComputerName example.com -Port 443` returned `RemoteAddress: 172.66.147.243` and `TcpTestSucceeded: True`.

### Q13 — `-WhatIf` and its `about_` topic
**Answer:** `-WhatIf` *"Displays a message that describes the effect of the command, instead of executing the command."* (overrides `$WhatIfPreference`, default `0` / disabled). Documented once in `about_CommonParameters` (`ABOUT_COMMONPARAMETERS`).
**Path:** `Get-Help about_Common*` → `Get-Help about_CommonParameters | Out-String -Stream | Select-String -Pattern "WhatIf" -Context 0,4`

### Q14 — write objects to CSV without overwriting
**Answer:** `Export-Csv` with the `-NoClobber` parameter. Help says: *"Use this parameter so that `Export-Csv` does not overwrite an existing file. By default, if the file exists in the specified path, `Export-Csv` overwrites the file without warning."*
**Path:** `Get-Command *csv*` → `Get-Help Export-Csv` → `Get-Help Export-Csv -Parameter NoClobber`
**Note:** `[-NoClobber]` showed up in the `Definition` and `ParameterSets` returned by `Get-Command *csv*`; plain `Get-Help Export-Csv` in the pipeline printed raw object properties (`syntax : @{syntaxItem=System.Management.Automation.PSObject[]}`), so `-Parameter NoClobber` was needed to read the explanation.

### Q15 — execution policy
**Answer:** Current execution policy: `RemoteSigned`. Cmdlet to change it: `Set-ExecutionPolicy` (`Microsoft.PowerShell.Security`). Value for current user only: `-Scope CurrentUser` (*"`CurrentUser` - Affects only the current user"*).
**Path:** `Get-ExecutionPolicy` → `Get-Command *ExecutionPolicy*` → `Get-Help Set-ExecutionPolicy -Parameter Scope`

## CMD comparison (Q1, Q2, Q3)

- **Q1 — stop a service:**
  - **CMD command:** `NET STOP service` or `sc <server> stop [service name]`.
  - **Help read:** `help`, `net help stop`, `sc stop /?`, `echo n | sc /?`.
  - **What I could not find:** `NET` is not listed in `help`. `net help stop` warns that *"some services are dependent on others. Stopping one service can stop others."* but gives no force switch equivalent to `-Force`. `sc stop /?` failed with `[SC] OpenService FAILED 123`, and `sc /?` listed `stop` as one line (`Sends a STOP request to a service`) with no force option documented (only a separate `EnumDepend` command).
- **Q2 — list folder contents recursively:**
  - **CMD command:** `DIR /S`
  - **Help read:** `dir /?` (`/S` — *"Displays files in specified directory and all subdirectories."*).
  - **What I could not find:** No usage examples and no description of output fields or properties.
- **Q3 — show hidden files:**
  - **CMD command:** `DIR /A:H`
  - **Help read:** `dir /?` (`[/A[[:]attributes]]`, `H` — *Hidden files*, `-` prefix means not).
  - **What I could not find:** `dir /?` marks the attribute letters as optional (`[/A[[:]attributes]]`) but does not explicitly explain what bare `/A` displays without letters, and includes no examples of combining multiple attributes.

## Closing paragraph — which shell's help was harder

CMD's help system was significantly harder to use than PowerShell 7's. When I did not know a command's name, PowerShell's `Get-Command -Verb Stop -Noun Service` and `Get-Command *csv*` pointed straight to the right command, whereas CMD's `help` list omitted `NET` completely even though `net help stop` works, and `SC` only appeared as a single summary line. PowerShell's parameter lookup was consistent: although `Get-Help Export-Csv` in the pipeline printed raw object fields (`syntax : @{syntaxItem=...}`), adding `-Parameter NoClobber` immediately returned the exact explanation, and the same `-Parameter` switch worked across `Stop-Service`, `Get-ChildItem`, `Get-WinEvent`, `Get-Process`, `Test-Connection`, and `Set-ExecutionPolicy`. In contrast, CMD tools did not agree on how to ask for help: `dir /?` printed a clean reference, `sc stop /?` treated `/?` as a service name and failed with `[SC] OpenService FAILED 123`, and `sc /?` started with `ERROR: Unrecognized command` before showing its command list. PowerShell also let me inspect output objects—`Get-Member` showed 20 memory-related properties on `System.Diagnostics.Process`, and checking `.GetType().FullName` confirmed `Get-Service` returns `System.ServiceProcess.ServiceController` (while `Get-Member` displayed the formatted line `System.Service.ServiceController#StartupType`)—whereas CMD outputs plain text with no metadata tool. Finally, PowerShell provided unified conceptual pages such as `about_Comparison_Operators` (explaining `-ceq`) and `about_CommonParameters` (explaining `-WhatIf` once across commands), whereas `dir /?` and `net help stop` contained zero usage examples.

## What did not work the first time

1. **Missing PowerShell 7 and `winget` in the VM:** Opening PowerShell initially launched Windows PowerShell 5.1 (Build `26100.9818`). Running `winget install --id Microsoft.PowerShell --source winget` and `pwsh --version` both failed with `CommandNotFoundException`, and `C:\Users\Aisulu\AppData\Local\Microsoft\WindowsApps\winget.exe` did not exist. Installed PowerShell 7.6.11 via the official MSI script (`iex "& { $(irm https://aka.ms/install-powershell.ps1) } -UseMSI"`).
2. **`Get-Command -Noun Item -CommandType Cmdlet` (Q7):** Failed with `Parameter set cannot be resolved using the specified named parameters.`; ran `Get-Command -Noun Item` and `(Get-Command -Noun Item).Count` instead (`9`).
3. **`Get-Command -Verb Create` (Q8):** Returned no results because `Create` is not an approved verb; confirmed `New` via `Get-Command -Verb New` and `Get-Verb`.
4. **`Test-NetConnection` vs `Test-Connection` (Q12):** Initially picked `Test-NetConnection`, which is listed as `CommandType: Function`; switched the main answer to the cmdlet `Test-Connection` (`-TcpPort`).
5. **`Get-Member` type name vs raw .NET type (Q10):** `Get-Service | Get-Member` printed `System.Service.ServiceController#StartupType`, so I checked `(Get-Service | Select-Object -First 1).GetType().FullName` separately to confirm `System.ServiceProcess.ServiceController`.
6. **`sc` help in CMD (Q1):** `sc stop /?` treated `/?` as a service name and failed with `[SC] OpenService FAILED 123: The filename, directory name, or volume label syntax is incorrect.` Running `echo n | sc /?` printed `The process tried to write to a nonexistent pipe.` in the CMD console (that console message was not captured inside `evidence/cmd-equivalents.txt`), and the saved output began with `ERROR: Unrecognized command`.

## Evidence

- [evidence/cmd-equivalents.txt](evidence/cmd-equivalents.txt) — raw CMD help outputs for `help`, Q1 (`net help stop`, `sc stop /?`, `sc /?`), and Q2/Q3 (`dir /?`)
- [evidence/help-session.txt](evidence/help-session.txt) — PowerShell 7.6.11 transcript recording the commands and outputs for Q1–Q15
