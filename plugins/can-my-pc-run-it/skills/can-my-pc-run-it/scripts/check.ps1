<#
Can My PC Run It? by Same Day AI (MIT). READ-ONLY: looks at graphics card, memory, processor and free disk space.
It changes nothing, installs nothing, opens no personal files and uses no internet.
  check.ps1                              this computer
  check.ps1 -Model "qwen 4"              one model on this computer
  check.ps1 -Gpu "RTX 3060" -Vram 12 -Ram 32     another computer (nothing is read from this one)
  check.ps1 -Cpu -Ram 16                 a computer with no graphics card
Same maths as https://samedayai.co/tools/can-my-pc-run-ai
#>
param([string]$Model="",[string]$Use="any",[int]$Context=8192,[string]$Gpu="",[double]$Vram=0,[double]$Ram=0,[string]$RamType="",[switch]$Cpu)
$ErrorActionPreference="Stop"; $inv=[Globalization.CultureInfo]::InvariantCulture
[Threading.Thread]::CurrentThread.CurrentCulture=$inv
$data=Join-Path (Split-Path -Parent $PSScriptRoot) "data"
$db=Get-Content (Join-Path $data "models.json") -Raw | ConvertFrom-Json
$gpus=(Get-Content (Join-Path $data "gpus.json") -Raw | ConvertFrom-Json).gpus
$notes=New-Object Collections.ArrayList

function Find-Card([string]$name,[double]$gb) {
  $low=$name.ToLower() -replace "\((r|tm)\)",""; $lap=$low -match "laptop|mobile|max-q"; $best=$null; $bs=-1e9
  foreach($g in $gpus){
    $isLap=$g.name -match " Laptop$"
    $key=(($g.name -replace "^(NVIDIA|AMD Radeon|Intel Arc)\s*","") -replace "\s*\d+ GB$","") -replace " Laptop$",""
    $first=($key.ToLower() -split " / ")[0]
    if($low -notmatch ("\b"+([regex]::Escape($first) -replace "\\ ","\s+")+"(?![\w])")){continue}
    if(($first -notmatch "ti|super") -and ($low -match ([regex]::Escape($first)+"\s+(ti|super)"))){continue}
    $s=$first.Length*10; if($isLap -eq [bool]$lap){$s+=5}; if($gb -gt 0){$s-=[Math]::Abs($g.vram-$gb)}
    if($s -gt $bs){$bs=$s;$best=$g}
  }
  $best
}
$manual=($Gpu -ne "" -or $Vram -gt 0 -or $Cpu)
$pc=[ordered]@{source=$(if($manual){"specs typed in"}else{"read from this computer"})}
$disk=$null; $cards=@()
if(-not $manual){
  $cs=Get-CimInstance Win32_ComputerSystem; $sticks=@(Get-CimInstance Win32_PhysicalMemory -ErrorAction SilentlyContinue)
  $sum=($sticks | Measure-Object Capacity -Sum).Sum
  if($Ram -le 0){ $Ram=[Math]::Round($(if($sum){$sum}else{$cs.TotalPhysicalMemory})/1GB) }
  if(-not $RamType -and $sticks.Count){ $t=[int]$sticks[0].SMBIOSMemoryType; $RamType=$(if($t -in 34,35){"ddr5"}elseif($t -in 26,30){"ddr4"}else{""}) }
  $pc.processor=((Get-CimInstance Win32_Processor | Select-Object -First 1).Name -replace "\s+"," ").Trim()
  try{ $disk=[Math]::Round((Get-PSDrive ($env:SystemDrive.TrimEnd(":"))).Free/1GB) }catch{}
  # true card memory: the driver's 64-bit registry value (Windows' normal AdapterRAM stops at 4 GB)
  $real=@{}
  Get-ItemProperty "HKLM:\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0*" -ErrorAction SilentlyContinue | ForEach-Object {
    $q=$_."HardwareInformation.qwMemorySize"; if($q -and $_.DriverDesc){ $real[$_.DriverDesc]=[Math]::Round([double]$q/1GB) } }
  foreach($v in (Get-CimInstance Win32_VideoController)){
    if(-not $v.Name -or $v.Name -match "Basic|Remote|Virtual|Parsec|DisplayLink|Meta "){continue}
    $gb=0; if($real.ContainsKey($v.Name)){$gb=$real[$v.Name]}
    $shared=(($v.Name -match "UHD|Iris|HD Graphics|Radeon\s*(\(TM\)\s*)?Graphics|Vega \d+ Graphics|Radeon \d{3}M") -or ($v.Name -match "Intel" -and $v.Name -notmatch "Arc.*[AB]\d{3}"))
    $cards+=[pscustomobject]@{name=$v.Name;gb=$gb;shared=$shared}
  }
  $pick=$cards | Where-Object {-not $_.shared -and $_.gb -ge 2} | Sort-Object gb -Descending | Select-Object -First 1
  if($pick){$Gpu=$pick.name;$Vram=$pick.gb}else{$Cpu=$true
    if($cards | Where-Object {-not $_.shared}){[void]$notes.Add("A graphics card was found but its memory could not be read. Ask the person for it (Task Manager, Performance, GPU, Dedicated GPU memory) and run again with -Gpu and -Vram.")}}
  $pc.all_graphics=@($cards | ForEach-Object {$_.name})
} else { if($Ram -le 0){$Ram=16;[void]$notes.Add("Memory was not given, so 16 GB was assumed.")} }
$ramBw=$(if($RamType -eq "ddr5"){80}else{50}); $bw=$null; $speedKnown=$true
if($Cpu){ $type="cpu"; $bw=$ramBw; $Vram=0; $pc.graphics="built-in graphics only" }
else {
  $type="gpu"; $c=Find-Card $Gpu $Vram
  if($c){ $bw=[double]$c.bw; if($Vram -le 0){$Vram=$c.vram;[void]$notes.Add("Card memory was not given, so $($c.vram) GB was assumed. Some cards are sold with different amounts.")}; $pc.graphics=$c.name }
  else { if($Vram -le 0){throw "This card is not in the list. Run again with -Vram and its memory in GB."}; $bw=250; $speedKnown=$false; $pc.graphics=$(if($Gpu){$Gpu}else{"graphics card"}); [void]$notes.Add("This card is not in our speed list. Whether models fit is still right, but do NOT quote a speed.") }
  $pc.graphics_memory_gb=$Vram
}
$pc.memory_gb=$Ram; $pc.memory_type=$(if($RamType){$RamType.ToUpper()}else{"unknown"}); if($null -ne $disk){$pc.free_disk_gb=$disk}

# ---- maths: mirrors samedayai.co (src/tools/pc-checker.js) ----
function Num($v){ if($null -eq $v){0.0}else{[double]$v} }
function Kv($m){
  if($m.layers -and $m.kv_heads -and $m.head_dim){ $l=$(if($m.full_attn_layers){$m.full_attn_layers}else{$m.layers}); return 2.0*$l*$m.kv_heads*$m.head_dim*$Context*2/1e9 }
  $p=$(if($m.params_b){[double]$m.params_b}else{8.0})-(Num $m.ngram_b); $k=$(if($p -le 5){.06}elseif($p -le 15){.12}elseif($p -le 40){.16}else{.25})
  $k*$(if($m.kv_scale){[double]$m.kv_scale}else{1.0})*$Context/1000 }
function Assess($m,$level){
  # models with ssd_table may read their lookup table from the SSD when memory is short, but never for the big "best" file
  $r=Fit $m $level $false
  if($r -and $r.fit -eq "no" -and $m.ssd_table -and $level -ne "best"){ $r=Fit $m $level $true; $r.ssd=($r.fit -ne "no") }
  $r }
function Fit($m,$level,$onSsd){
  $f=$m.files.$level; if(-not $f){return $null}; $gb=[double]$f.gb
  $table=$(if($null -ne $f.table_gb){[double]$f.table_gb}elseif($m.ram_table_frac){$gb*$m.ram_table_frac}else{Num $m.ram_table_gb}); $w=$gb-$table; if($onSsd){$table=0.0}; $kv=Kv $m
  $usable=[Math]::Max(0,$Ram-5); $bpp=$w/[Math]::Max(.1,$(if($m.params_b){[double]$m.params_b}else{1.0})-(Num $m.ngram_b))
  $act=$(if($m.active_b){[double]$m.active_b}elseif($m.params_b){[double]$m.params_b}else{1.0})*$bpp
  $moe=($m.active_b -and $m.params_b -and $m.active_b -lt $m.params_b*.5); $eff=$(if($moe){.3}else{.6})
  $r=[pscustomobject]@{m=$m;level=$level;quant=$f.quant;gb=$gb;fit="no";tps=0.0;short=0.0;spill=0.0;ssd=$false}
  if($type -eq "cpu"){ $n=$w+$kv+$table+.5; if($n -gt $usable){$r.short=$n-$usable;return $r}; $r.fit="full";$r.tps=$bw*.48/$act;return $r }
  $v=$Vram*.94; if(($w+$kv+.8) -le $v -and $table -le $usable){$r.fit="full";$r.tps=$bw*$eff/$act;return $r}
  $on=[Math]::Max(0,$v-$kv-.8); $sp=[Math]::Max(0,$w-$on); if(($sp+$table) -gt $usable*.9 -or $on -le 0){$r.short=[Math]::Max(.1,$sp+$table-$usable*.9);return $r}
  $fr=$sp/$w; $r.fit="split";$r.spill=$sp;$r.tps=1/($act*(1-$fr)/($bw*$eff)+$act*$fr/($ramBw*.8)); $r }
function Quality($m){ $p=$(if($m.params_b){[double]$m.params_b}else{1.0})-(Num $m.ngram_b); $a=$(if($m.active_b){[double]$m.active_b}else{$p}); [Math]::Sqrt($p*[Math]::Min($p,$a)) }
function Rank($r){ (Quality $r.m)*$(if($r.ssd){.9}else{1.0}) }
function Words($t){ if($t -ge 25){"fast, faster than you can read"}elseif($t -ge 10){"smooth, about reading speed"}elseif($t -ge 4){"usable, a bit slower than reading"}elseif($t -ge 1.5){"slow, fine for short questions"}else{"too slow to enjoy"} }
function Show($r){
  $o=[ordered]@{name=$r.m.name;maker=$r.m.maker;good_for=@($r.m.uses);answer=$(if($r.fit -eq "no"){"no, it needs more memory"}elseif(-not $speedKnown){"yes, it fits"}elseif($r.tps -ge 10){"yes, it runs well"}elseif($r.tps -ge 4){"yes, but a bit slowly"}else{"it fits, but it would be too slow to enjoy"})}
  if($r.fit -ne "no"){ $o.download_gb=[Math]::Round($r.gb,1);$o.file_version=$r.quant; if($r.fit -eq "split"){$o.shares_normal_memory="yes, so the speed is less certain; other open programs can slow it down"}
    if($r.ssd){$o.needs_fast_ssd="yes: part of this model is read from the SSD while it runs, so it needs a fast (NVMe) one"}
    if($r.m.files.($r.level).parts -gt 1){$o.ollama_note="Ollama cannot fetch this file from Hugging Face because it comes in several parts. LM Studio and llama.cpp can."}
    if($speedKnown){$lo=[Math]::Max(1,[Math]::Round($r.tps*.7));$hi=[Math]::Max(1,[Math]::Round($r.tps*1.3));$o.speed=Words $r.tps;$o.estimated_tokens_per_second=$(if($lo -eq $hi){"$lo"}else{"$lo-$hi"})}
    $needd=[Math]::Ceiling($r.gb+10); $o.disk_space=$(if($null -eq $disk){"unknown: they need about $needd GB free (the download plus 10 GB spare)"}elseif($disk -ge $needd){"ok"}else{"not enough: free up about $($needd-$disk) GB first (this keeps 10 GB spare for Windows)"}) }
  else {$o.smallest_download_gb=[Math]::Round($r.gb,1);$o.memory_short_by_gb=[Math]::Round([Math]::Max(.1,$r.short),1)}
  if($r.m.note){$o.note=$r.m.note}; if($r.m.page){$o.page=$r.m.page}; $o.official_files="https://huggingface.co/"+$r.m.repo; [pscustomobject]$o }
function Row($m){
  foreach($lv in "best","balanced","small"){ $r=Assess $m $lv; if($r -and $r.fit -ne "no" -and $r.tps -ge $(if($lv -eq "best"){10}else{4})){return $r} }
  $last=$null; foreach($lv in "balanced","small"){ $r=Assess $m $lv; if($r){ if($r.fit -ne "no"){return $r}; $last=$r } }; $last }
$rows=@($db.models | Where-Object {$Use -eq "any" -or $_.uses -contains $Use} | ForEach-Object {Row $_} | Where-Object {$_})
$out=[ordered]@{tool="Can My PC Run It? by Same Day AI";model_list_updated=$db.updated;your_pc=[pscustomobject]$pc}
$flat={param($s) ($s.ToLower() -replace "[^a-z0-9]","")}
if($Model){
  $q=& $flat $Model; $hit=@($rows | Where-Object {(& $flat $_.m.name).Contains($q)})
  if(-not $hit.Count){ $ws=@($Model.ToLower() -split "[^a-z0-9.]+" | Where-Object {$_}); $hit=@($rows | Where-Object {$n=$_.m.name.ToLower(); -not @($ws | Where-Object {-not $n.Contains($_)}).Count}) }
  if($hit.Count){[void]$notes.Add("Tell them the full model name you matched, in case they meant another one."); $out.asked_about=@($hit | Select-Object -First 8 | ForEach-Object {Show $_})}
  else{$out.asked_about=@();[void]$notes.Add("'$Model' is not in our list. Say so plainly, ask if they meant another name, and do not guess its size or whether it exists.");$out.models_we_know=@($db.models | ForEach-Object {$_.name})}
}
$ok=@($rows | Where-Object {$_.fit -ne "no" -and $_.tps -ge 4}); $sm=@($ok | Where-Object {$_.tps -ge 10}); $pool=$(if($sm.Count){$sm}else{$ok})
$smart=$pool | Sort-Object {Rank $_} -Descending | Select-Object -First 1
if($smart){ $picks=[ordered]@{}
  $fast=$ok | Where-Object {$_.tps -ge 25 -and $_.m.name -ne $smart.m.name} | Sort-Object {Rank $_} -Descending | Select-Object -First 1; if($fast){$picks.fast_and_good=Show $fast}
  $light=$ok | Where-Object {$_.m.name -ne $smart.m.name -and (-not $fast -or $_.m.name -ne $fast.m.name)} | Sort-Object gb | Select-Object -First 1; if($light){$picks.smallest_download=Show $light}
  $room=$null; if($null -ne $disk -and $smart.gb+10 -gt $disk){ $room=$pool | Where-Object {$_.gb+10 -le $disk} | Sort-Object {Rank $_} -Descending | Select-Object -First 1; }
  $first=$(if($room){$room}else{$smart}); if($first.m.name -ne $smart.m.name){$picks.smartest_that_runs_well=Show $smart}; foreach($k in @($picks.Keys)){if($picks[$k].name -eq $first.m.name){$picks.Remove($k)}}; $out.start_with=Show $first; $out.other_choices=[pscustomobject]$picks } else {[void]$notes.Add("Nothing in the list runs at a usable speed on these specs.")}
$out.run_well=@($rows | Where-Object {$_.fit -ne "no" -and $_.tps -ge 10} | Sort-Object {Rank $_} -Descending | ForEach-Object {$_.m.name})
$out.run_slowly=@($rows | Where-Object {$_.fit -ne "no" -and $_.tps -lt 10} | ForEach-Object {$_.m.name}); $out.too_big=@($rows | Where-Object {$_.fit -eq "no"} | ForEach-Object {$_.m.name})
if($null -ne $disk -and $disk -lt 40){[void]$notes.Add("Only $disk GB is free on the main drive. Mention this before suggesting a download.")}
# the person's own result page: holds only the specs below, nothing is sent unless they open it
$near=@(8,16,24,32,48,64,96,128,192) | Sort-Object {[Math]::Abs($_-$Ram)} | Select-Object -First 1; $rt=$(if($RamType){$RamType}else{"unsure"}); $q=$null
if($type -eq "cpu"){$q="type=cpu&ram=$near&ramtype=$rt"}elseif($c -and $c.vram -eq $Vram){$q="type=gpu&gpu=$($c.id)&ram=$near&ramtype=$rt"}
$out.share_page=$(if($q){"https://samedayai.co/tools/can-my-pc-run-ai?$q&use=any&ctx=8192&utm_source=claude&utm_medium=plugin&utm_campaign=can-my-pc-run-it"}else{$null})
$out.notes=@($notes); $out.speed_note="Speeds are estimates, not tests."
([pscustomobject]$out | ConvertTo-Json -Depth 6) -replace '\\u0026','&' -replace '\\u0027',"'"
