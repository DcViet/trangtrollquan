# Chép âm thanh CC0 của Kenney vào assets/audio/sfx với tên game dùng.
# Cách dùng:
#   1. Tải 3 gói (miễn phí, CC0) từ kenney.nl: "UI Audio", "Interface Sounds", "Impact Sounds"
#   2. Giải nén cả ba vào MỘT thư mục, ví dụ E:\kenney
#   3. Chạy:  powershell -File tools\import_sounds.ps1 -Src E:\kenney
param([Parameter(Mandatory = $true)][string]$Src)

$dst = Join-Path $PSScriptRoot "..\assets\audio\sfx"
New-Item -ItemType Directory -Force $dst | Out-Null

# tên trong game -> tên file Kenney (tìm theo tên, không phân biệt thư mục)
$map = @{
	"ui_click"  = "click_001.ogg"        # Interface Sounds
	"place"     = "drop_002.ogg"         # Interface Sounds
	"pickup"    = "confirmation_001.ogg" # Interface Sounds
	"hit"       = "impactSoft_medium_001.ogg"   # Impact Sounds
	"splash"    = "impactPlate_medium_000.ogg"  # Impact Sounds (tạm thay tiếng nước)
	"caught"    = "error_006.ogg"        # Interface Sounds
	"duel_ok"   = "confirmation_002.ogg"
	"duel_fail" = "error_004.ogg"
	"badge"     = "bong_001.ogg"
	"levelup"   = "select_007.ogg"
	"win"       = "switch_006.ogg"
}

$found = 0
foreach ($k in $map.Keys) {
	$f = Get-ChildItem -Path $Src -Recurse -Filter $map[$k] -File | Select-Object -First 1
	if ($f) {
		Copy-Item $f.FullName (Join-Path $dst "$k.ogg") -Force
		$found++
		Write-Host "OK   $k  <-  $($f.Name)"
	} else {
		Write-Host "THIẾU $k  (không thấy $($map[$k]))"
	}
}
Write-Host "Đã chép $found / $($map.Count). Mở lại Godot (hoặc chạy godot --headless --import) để nhận file."
